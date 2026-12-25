unit test_debugtexts;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.debug.protocol, tyfpcode.debug.payload, test_debugprograms,
  test_debugthreads;

type
  TDebugTextTests = class(TDebugThreadCase)
  private
    function Changed(const AExpression, AValue: string;
      AFrame: Integer = 0): string;
    function LineNamed(const AName: string): TTyDebugVariable;
    function LinesOf(AVerb: TTyDebugVerb; const APayload: string):
      TTyDebugLines;
    function Written: string;
    procedure DeclareNote;
    procedure DeclareOf(const AName, AType: string);
  protected
    procedure SetUp; override;
  published
    procedure EveryKindOfTextIsChanged;
    procedure ATextThatIsSharedStaysWithTheOthers;
    procedure TextsBecomeEmptyAndFullAgain;
    procedure ATextTooLongForItsPlaceIsRefused;
    procedure ACharacterTheCodePageLacksIsRefused;
    procedure FieldsOfAnObjectAreChanged;
    procedure APropertyIsChangedThroughItsFunction;
    procedure PropertiesOfEveryKindAreChanged;
    procedure AValueOfTheWrongKindIsRefused;
    procedure APropertyThatRaisesKeepsItsValue;
    procedure APropertyThatHangsIsGivenUp;
    procedure APropertyWithoutAWriteFunctionCanOnlyBeRead;
    procedure ADeclaredPropertyIsChangedToo;
    procedure LinesSayWhatCanBeChanged;
    procedure ATextOfAnotherThreadIsChanged;
    procedure ATextIsChangedWhereNothingCanBeCalled;
    procedure AParameterLeavesTheTextOfItsCaller;
    procedure DeclaredPropertiesOfEveryKindAreChanged;
    procedure BroadNumbersReachTheirFunctionOrAreRefused;
    procedure ACharacterIsTypedByItsNumber;
    procedure AVariableInAFinallyBlockIsChanged;
  end;

implementation

const
  Chinese = #$E4#$B8#$AD#$E6#$96#$87;
  Umlaut = #$C3#$A4;

procedure TDebugTextTests.SetUp;
begin
  inherited SetUp;
  FSource := 'people.pas';
end;

function TDebugTextTests.Changed(const AExpression, AValue: string;
  AFrame: Integer): string;
var
  Answer: TTyDebugResponse;
  Reason: string;
  Value: TTyDebugValue;
begin
  AssertTrue('it is answered', FHarness.Ask(dbgSetValue,
    EncodeDebugAssignment(AExpression, AValue), Answer, AFrame));
  if Answer.Outcome <> dbgOk then
    Exit('refused: ' + Answer.Reason);
  AssertTrue(DecodeDebugValue(Answer.Payload, Value, Reason));
  Result := Value.Value;
end;

function TDebugTextTests.LinesOf(AVerb: TTyDebugVerb;
  const APayload: string): TTyDebugLines;
var
  Answer: TTyDebugResponse;
  Reason: string;
begin
  AssertTrue(FHarness.Ask(AVerb, APayload, Answer));
  AssertTrue(Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue(DecodeDebugLines(Answer.Payload, Result, Reason));
end;

function TDebugTextTests.LineNamed(const AName: string): TTyDebugVariable;
begin
  for Result in LinesOf(dbgVariables, '').Lines do
    if SameText(Result.Name, AName) then
      Exit;
  Fail('there is no ' + AName);
end;

function TDebugTextTests.Written: string;
var
  Start: Integer;
begin
  Result := StringReplace(Output, #13, '', [rfReplaceAll]);
  Start := Pos('texts'#10, Result);
  AssertTrue('it wrote its texts: ' + Result, Start > 0);
  Delete(Result, 1, Start + 5);
  Result := Copy(Result, 1, Pos(#10, Result) - 1);
end;

procedure TDebugTextTests.EveryKindOfTextIsChanged;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('''longer than it was before''', Changed('First',
    '''longer than it was before'''));
  AssertEquals('''' + Chinese + '''', Changed('Letters', Chinese));
  AssertEquals('''' + Chinese + '''', Changed('Broad', Chinese));
  AssertEquals('''' + Chinese + '''', Changed('Tale', '''' + Chinese +
    ''''));
  AssertEquals('''five!''', Changed('Short', 'five!'));
  AssertEquals('''much longer''', Changed('Loose', 'much longer'));
  AssertEquals('''all eigh''', Changed('Chars', 'all eigh'));
  RunToTheEnd;
  AssertEquals('longer than it was before!|first 0|!|' + Chinese +
    '!|' + Chinese + '!|' + Chinese + '!|five!|much longer|all eigh|' +
    'first 0|Ann|26 3 3 1252', Written);
  AssertTrue('nothing is lost: ' + Output,
    Pos('0 unfreed memory blocks', Output) > 0);
end;

procedure TDebugTextTests.ATextThatIsSharedStaysWithTheOthers;
begin
  StopAt(['WriteLn(''texts'')']);
  Changed('First', 'mine');
  AssertEquals('''first 0''', Asked('Second'));
  Changed('Second', 'yours');
  AssertEquals('''mine''', Asked('First'));
  RunToTheEnd;
  AssertTrue(Output, Pos('0 unfreed memory blocks', Output) > 0);
end;

procedure TDebugTextTests.TextsBecomeEmptyAndFullAgain;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('''''', Changed('First', ''''''));
  AssertEquals('''''', Changed('Broad', ''));
  AssertEquals('''''', Changed('Tale', ''));
  AssertEquals('''''', Changed('Short', ''));
  AssertEquals('''full''', Changed('Empty', 'full'));
  AssertEquals('True', Asked('First = '''''));
  RunToTheEnd;
  AssertEquals('!|first 0|full!|!|letters 0!|!||loose|chars|first 0|Ann|1 1 1 ' +
    '1252', Written);
  AssertTrue(Output, Pos('0 unfreed memory blocks', Output) > 0);
end;

procedure TDebugTextTests.ATextTooLongForItsPlaceIsRefused;
begin
  StopAt(['WriteLn(''texts'')']);
  if DebuggeeFormat = '-gw3' then
    AssertEquals('refused: the text takes 6 bytes. The debug information ' +
      'does not say how many fit, and only the present 5 are safe.',
      Changed('Short', 'sixsix'))
  else
    AssertEquals('refused: the text takes 11 bytes, and there is room for ' +
      '10.', Changed('Short', 'elevenchars'));
  AssertEquals('refused: the text takes 300 bytes, and there is room for ' +
    '255.', Changed('Loose', StringOfChar('x', 300)));
  AssertEquals('refused: the text takes 9 bytes, and there is room for 8.',
    Changed('Chars', 'ninechars'));
  AssertEquals('it is as it was', '''short''', Asked('Short'));
end;

procedure TDebugTextTests.ACharacterTheCodePageLacksIsRefused;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('refused: the code page 1252 of this string lacks a ' +
    'character of the text.', Changed('Old', Chinese));
  AssertEquals('''old 0''', Asked('Old'));
  AssertEquals('it is shown as it reads', '''' + Umlaut + '''',
    Changed('Old', Umlaut));
  RunToTheEnd;
  AssertTrue('it keeps its code page: ' + Written, Pos(' 1252', Written) >
    0);
end;

procedure TDebugTextTests.FieldsOfAnObjectAreChanged;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('''Eve''', Changed('Person.FName', 'Eve'));
  AssertEquals('''nick''', Changed('Person.FNick', 'nick'));
  RunToTheEnd;
  AssertTrue(Written, Pos('|Eve|', Written) > 0);
  AssertEquals('no function was called', 0, Pos('named', Output));
end;

procedure TDebugTextTests.APropertyIsChangedThroughItsFunction;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('''Bob''', Changed('Person.Name', '''Bob'''));
  AssertEquals('''Bob''', Asked('Person.FName'));
  RunToTheEnd;
  AssertTrue(Output, Pos('named Bob', Output) > 0);
  AssertTrue(Written, Pos('|Bob|', Written) > 0);
  AssertTrue(Output, Pos('0 unfreed memory blocks', Output) > 0);
end;

procedure TDebugTextTests.PropertiesOfEveryKindAreChanged;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('42', Changed('Person.Age', '42'));
  AssertEquals('True', Changed('Person.IsHere', 'true'));
  AssertEquals('moCross', Changed('Person.Mood', 'moCross'));
  AssertEquals('''' + Chinese + '''', Changed('Person.Title', Chinese));
  AssertEquals('''Annie''', Changed('Person.Nick', 'Annie'));
  AssertEquals('''Z''', Changed('Person.First', 'Z'));
  AssertEquals('''Znn''', Asked('Person.FName'));
  if DebuggeeCompilerIsUsual then
    AssertEquals('1.85', Changed('Person.Height', '1.85'))
  else
    AssertEquals('refused: a value of this type cannot be changed.',
      Changed('Person.Height', '1.85'));
  RunToTheEnd;
end;

procedure TDebugTextTests.AValueOfTheWrongKindIsRefused;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('refused: "many" is no value for it.',
    Changed('Person.Age', 'many'));
  AssertEquals('refused: "99999999999" is no value for it.',
    Changed('Person.Age', '99999999999'));
  AssertEquals('refused: "moBad" is no value for it.',
    Changed('Person.Mood', 'moBad'));
  AssertEquals('refused: a value of this type cannot be changed.',
    Changed('Person', 'x'));
  AssertEquals('0', Asked('Person.Age'));
end;

procedure TDebugTextTests.APropertyThatRaisesKeepsItsValue;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('refused: the property raised an exception.',
    Changed('Person.Name', ''));
  AssertEquals('''Ann''', Asked('Person.Name'));
  RunToTheEnd;
  AssertTrue('the program goes on: ' + Written, Pos('|Ann|', Written) > 0);
end;

procedure TDebugTextTests.APropertyThatHangsIsGivenUp;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('refused: the property did not answer in 1 s.',
    Changed('Person.Age', '1000'));
  AssertEquals('0', Asked('Person.Age'));
  AssertEquals('and the next one works', '7', Changed('Person.Age', '7'));
  RunToTheEnd;
  AssertTrue(Written, Pos('|Ann|', Written) > 0);
end;

procedure TDebugTextTests.APropertyWithoutAWriteFunctionCanOnlyBeRead;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('refused: this property can only be read.',
    Changed('Person.Loud', 'quiet'));
end;

procedure TDebugTextTests.DeclareOf(const AName, AType: string);
var
  Answer: TTyDebugResponse;
  Declared: TTyDebugDeclarations;
begin
  SetLength(Declared, 1);
  Declared[0].ClassName_ := 'TPerson';
  SetLength(Declared[0].Properties, 1);
  Declared[0].Properties[0].Name := AName;
  Declared[0].Properties[0].TypeName := AType;
  Declared[0].Properties[0].Reader := 'F' + AName;
  Declared[0].Properties[0].Writer := 'Set' + AName;
  AssertTrue(FHarness.Ask(dbgDeclared, EncodeDebugDeclarations(Declared),
    Answer));
end;

procedure TDebugTextTests.AParameterLeavesTheTextOfItsCaller;
begin
  StopAt(['WriteLn(''greets ''']);
  AssertEquals('''new''', Changed('AName', 'new'));
  AssertEquals('''other''', Changed('AOther', 'other'));
  AssertEquals('''wide''', Changed('AWide', 'wide'));
  AssertEquals('refused', Copy(Changed('AOld', 'old'), 1, 7));
  RunToTheEnd;
  AssertTrue(Output, Pos('greets new other wide tale 0!', Output) > 0);
  AssertTrue('the caller has its own: ' + Output,
    Pos('kept solo 0 duo 0 broad 0! tale 0!', Output) > 0);
  AssertEquals('nothing is freed twice: ' + Output, 0,
    Pos('Marked memory', Output) + Pos('exception', Output) +
    Pos('Runtime error', Output));
end;

procedure TDebugTextTests.DeclaredPropertiesOfEveryKindAreChanged;
var
  Told: string;
begin
  StopAt(['WriteLn(''texts'')']);
  DeclareOf('Weight', 'Double');
  Told := Changed('Person.Weight', '2.25');
  if DebuggeeCompilerIsUsual then
    AssertEquals('2.25', Told)
  else
    AssertEquals('a coprocessor value is not passed', 'refused',
      Copy(Told, 1, 7));
  if not DebuggeeCompilerIsUsual then
    AssertEquals('1.5', Asked('Person.FWeight'));
  DeclareOf('Small', 'ShortString');
  AssertEquals('refused', Copy(Changed('Person.Small', 'tiny'), 1, 7));
  AssertEquals('''small''', Asked('Person.FSmall'));
  RunToTheEnd;
end;

procedure TDebugTextTests.BroadNumbersReachTheirFunctionOrAreRefused;
const
  Broad = '5000000000';
begin
  StopAt(['WriteLn(''texts'')']);
  DeclareOf('Score', 'Int64');
  if DebuggeeCompilerIsUsual then
  begin
    AssertEquals(Broad, Changed('Person.Total', Broad));
    AssertEquals(Broad, Changed('Person.Score', Broad));
    AssertEquals(Broad, Asked('Person.FTotal'));
    AssertEquals(Broad, Asked('Person.FScore'));
  end
  else
  begin
    AssertEquals('refused', Copy(Changed('Person.Total', Broad), 1, 7));
    AssertEquals('refused', Copy(Changed('Person.Score', Broad), 1, 7));
    AssertEquals('0', Asked('Person.FTotal'));
    AssertEquals('1', Asked('Person.FScore'));
  end;
  RunToTheEnd;
end;

procedure TDebugTextTests.ACharacterIsTypedByItsNumber;
begin
  StopAt(['WriteLn(''texts'')']);
  AssertEquals('#$0A', Changed('Person.Key', '#10'));
  AssertEquals('''#''', Changed('Person.Key', '#'));
  AssertEquals('''x''', Changed('Person.Key', '''x'''));
end;

procedure TDebugTextTests.AVariableInAFinallyBlockIsChanged;
begin
  FProgram := 'steps.lpr';
  FSource := FProgram;
  StopAt(['passes end']);
  AssertEquals('''mine''', Changed('Text', 'mine'));
  AssertEquals('''mine''', Asked('Text'));
end;

procedure TDebugTextTests.DeclareNote;
var
  Answer: TTyDebugResponse;
  Declared: TTyDebugDeclarations;
begin
  SetLength(Declared, 1);
  Declared[0].ClassName_ := 'TPerson';
  SetLength(Declared[0].Properties, 1);
  Declared[0].Properties[0].Name := 'Note';
  Declared[0].Properties[0].TypeName := 'string';
  Declared[0].Properties[0].Reader := 'GetNote';
  Declared[0].Properties[0].Writer := 'SetNote';
  AssertTrue(FHarness.Ask(dbgDeclared, EncodeDebugDeclarations(Declared),
    Answer));
end;

procedure TDebugTextTests.ADeclaredPropertyIsChangedToo;
begin
  StopAt(['WriteLn(''texts'')']);
  DeclareNote;
  AssertEquals('''new.''', Changed('Person.Note', 'new'));
  AssertEquals('''new''', Asked('Person.FNote'));
  RunToTheEnd;
  AssertTrue(Output, Pos('0 unfreed memory blocks', Output) > 0);
end;

procedure TDebugTextTests.LinesSayWhatCanBeChanged;
var
  Index: Integer;
  Line: TTyDebugVariable;
  Lines: TTyDebugLines;
  Name_, Seen: string;
  Opening: TTyDebugOpening;
begin
  StopAt(['WriteLn(''texts'')']);
  DeclareNote;
  for Name_ in TStringArray.Create('First', 'Empty', 'Broad', 'Letters',
    'Tale', 'Short', 'Loose', 'Chars') do
    AssertTrue(Name_ + ' can be changed', LineNamed(Name_).CanChange);
  AssertFalse('an object cannot', LineNamed('Person').CanChange);
  Opening := Default(TTyDebugOpening);
  Opening.Number := LineNamed('Person').Number;
  Opening.Number := LinesOf(dbgOpen, EncodeDebugOpening(Opening)).
    Lines[0].Number;
  Lines := LinesOf(dbgOpen, EncodeDebugOpening(Opening));
  SetLength(Opening.Chosen, Length(Lines.Lines));
  for Index := 0 to High(Lines.Lines) do
    Opening.Chosen[Index] := Index;
  Seen := '';
  for Line in LinesOf(dbgRead, EncodeDebugOpening(Opening)).Lines do
    if Line.CanChange then
      Seen := Seen + Line.Name + ' ';
  if DebuggeeCompilerIsUsual then
    AssertEquals('Age First Height IsHere Key Mood Name Nick Note Title ' +
      'Total ', Seen)
  else
    AssertEquals('Age First IsHere Key Mood Name Nick Note Title ', Seen);
end;

procedure TDebugTextTests.ATextOfAnotherThreadIsChanged;
var
  Frame: Integer;
begin
  StopAt(['WriteLn(''texts'')']);
  Frame := FrameWithSource(FramesOf(Named('Waiter').Number));
  AssertEquals('''Wendy''', Changed('Person.Name', 'Wendy', Frame));
  AssertEquals('''other''', Changed('FReason', 'other', Frame));
  RunToTheEnd;
  AssertTrue(Output, Pos('named Wendy', Output) > 0);
  AssertTrue(Output, Pos('0 unfreed memory blocks', Output) > 0);
end;

procedure TDebugTextTests.ATextIsChangedWhereNothingCanBeCalled;
var
  Frame: Integer;
begin
  FSource := 'threads.lpr';
  FArgument := 'wait';
  StopAt([PauseInstead]);
  AssertTrue(FStop.Reason = dsrPause);
  Frame := FrameWithSource(FramesOf(Named('Waiter').Number));
  AssertEquals('''other''', Changed('FReason', 'other', Frame));
  AssertEquals('''other''', Asked('FReason', Frame));
  AssertEquals('refused: functions can only be called when the program ' +
    'stopped in code of its own.', Changed('Person.Name', 'Wendy', Frame));
end;

initialization
  RegisterTest(TDebugTextTests);
end.
