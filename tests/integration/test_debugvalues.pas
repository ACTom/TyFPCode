unit test_debugvalues;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, fpcunit, testregistry,
  tyfpcode.debug.protocol, tyfpcode.debug.payload, test_debugworker,
  test_support;

type
  TDebugValueCase = class(TTestCase)
  private
    FArgument: string;
    FFirstLine: string;
    FFrame: Integer;
    FHarness: TTyDebugHarness;
    FRoot: string;
  protected
    procedure Declare;
    function Ask(const AExpression: string; AReads: Boolean = True;
      ACalls: Boolean = False; AWhole: Boolean = False): TTyDebugLines;
    function Asked(const AExpression: string; AReads: Boolean = True;
      ACalls: Boolean = False): string;
    function Lines(AVerb: TTyDebugVerb; const APayload: string):
      TTyDebugLines;
    function Local(const AName: string): TTyDebugVariable;
    function Named(const ALines: TTyDebugLines;
      const AName: string): TTyDebugVariable;
    function Names(const ALines: TTyDebugLines): string;
    function Open(const ALine: TTyDebugVariable): TTyDebugLines;
    function Properties(const ALine: TTyDebugVariable): TTyDebugVariable;
    function Read(const ALine: TTyDebugVariable; const ANames: array of string;
      AAgain: Boolean = False): string;
    procedure GoOnToTheLine;
    procedure StopInside;
    function DebugFormat: string; virtual;
    procedure SetUp; override;
    procedure TearDown; override;
  end;

  TDebugValueTests = class(TDebugValueCase)
  private
    function Assigned_(const AExpression, AValue: string): string;
  published
    procedure EachKindOfLocalSaysWhatItIs;
    procedure AnObjectIsShownAsWhatItIs;
    procedure AnObjectOpensLevelByLevel;
    procedure ARecordAPointerAndAnEventOpen;
    procedure ArraysOpenInHundreds;
    procedure PropertiesAreListedOnce;
    procedure PropertiesThatNeedNoCallAreThereAtOnce;
    procedure PropertiesAreReadThroughTheirFunctions;
    procedure DeclaredPropertiesAreReadToo;
    procedure APropertyThatRaisesSaysSo;
    procedure APropertyThatHangsIsGivenUp;
    procedure TheProgramGoesOnAfterAHangingProperty;
    procedure ExpressionsReadProperties;
    procedure NothingIsCalledUnasked;
    procedure FunctionsAreCalledWhenWrittenOut;
    procedure AFormatFollowsAComma;
    procedure AValueIsViewedAsAnotherType;
    procedure ALongTextIsCutUnlessAskedFor;
    procedure AnObjectBehindAnInterfaceHasItsOwnFields;
    procedure AnObjectBehindAPropertyOpens;
    procedure APropertyThatIsARecordOpens;
    procedure AnIndexReachesTheReadFunction;
    procedure ASpecialisedClassShowsItsOwnFields;
    procedure PropertiesAreReadWhereAnExceptionStopped;
    procedure PropertiesAreReadInACallersFrame;
    procedure AnArrayThatGrowsIsSeenToGrow;
    procedure AFormattedValueCanBeChanged;
    procedure WhatWaitsForAStepIsLetGo;
    procedure NumbersEndWithTheStop;
    procedure AFieldOfOneNameInTwoClassesIsTold;
  end;

  TDebugOldFormatTests = class(TDebugValueCase)
  protected
    function DebugFormat: string; override;
  published
    procedure TextsAreTextsAndNotAddresses;
    procedure ObjectsOpenAndAreRead;
  end;

implementation

const
  RealCompilerPath = 'C:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe';
  CompilerVariable = 'TYFPCODE_DEBUGGEE_FPC';
  FormatVariable = 'TYFPCODE_DEBUGGEE_FORMAT';

var
  CompiledObjects: TStringList;

function ObjectsSource: string;
begin
  Result := ExpandFileName(TestsDirectory + 'fixtures' + PathDelim +
    'debug' + PathDelim + 'objects.lpr');
end;

function TDebugValueCase.DebugFormat: string;
begin
  Result := SysUtils.GetEnvironmentVariable(FormatVariable);
  if Result = '' then
    Result := '-gw3';
end;

function ObjectsPath(const AFormat: string): string;
var
  Compiler, ObjectsFolder, Output: string;
begin
  Result := CompiledObjects.Values[AFormat];
  if Result <> '' then
    Exit;
  Compiler := SysUtils.GetEnvironmentVariable(CompilerVariable);
  if Compiler = '' then
    Compiler := RealCompilerPath;
  ObjectsFolder := CreateTestDirectory('tyfpcode-objects-');
  if not RunCommand(Compiler, ['-MObjFPC', '-Scghi', '-O-', AFormat,
    '-gl',
    '-FE' + ObjectsFolder, '-FU' + ObjectsFolder, ObjectsSource], Output,
    [poNoConsole]) then
    raise Exception.Create('the program did not compile: ' + Output);
  Result := IncludeTrailingPathDelimiter(ObjectsFolder) + 'objects.exe';
  CompiledObjects.Values[AFormat] := Result;
end;

procedure RemoveObjects;
var
  FailedPath: string;
  Index: Integer;
begin
  for Index := 0 to CompiledObjects.Count - 1 do
    RemoveTestTree(ExtractFileDir(CompiledObjects.ValueFromIndex[Index]),
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  FreeAndNil(CompiledObjects);
end;

function StopLine(const ASnippet: string =
  'AShape.Count := Turn;'): Integer;
var
  Text: TStringList;
begin
  Text := TStringList.Create;
  try
    Text.LoadFromFile(ObjectsSource);
    for Result := 1 to Text.Count do
      if Pos(ASnippet, Text[Result - 1]) > 0 then
        Exit;
  finally
    Text.Free;
  end;
  raise Exception.Create('the program has no line to stop at');
end;

procedure TDebugValueCase.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('debugvalues');
  FHarness := TTyDebugHarness.Create;
end;

procedure TDebugValueCase.TearDown;
var
  FailedPath: string;
begin
  FreeAndNil(FHarness);
  RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
    FailedPath);
  inherited TearDown;
end;

procedure TDebugValueCase.StopInside;
var
  Answer: TTyDebugResponse;
  Launch: TTyDebugLaunch;
  Places: TTyDebugBreakpointSet;
  Reason: string;
  Stop: TTyDebugStop;
begin
  AssertTrue('the adapter starts', FHarness.Start(['--session=test'],
    Answer));
  Places := Default(TTyDebugBreakpointSet);
  Places.FileName := ObjectsSource;
  SetLength(Places.Lines, 1);
  Places.Lines[0].Line := StopLine;
  if FFirstLine <> '' then
  begin
    SetLength(Places.Lines, 2);
    Places.Lines[1].Line := StopLine(FFirstLine);
  end;
  FHarness.Ask(dbgBreakpoints, EncodeDebugBreakpointSet(Places), Answer);
  Launch := Default(TTyDebugLaunch);
  Launch.ExecutablePath := ObjectsPath(DebugFormat);
  Launch.WorkingDirectory := FRoot;
  if FArgument <> '' then
    Launch.Arguments := [FArgument];
  Launch.OutputPath := IncludeTrailingPathDelimiter(FRoot) + 'out.txt';
  AssertTrue('the program starts: ' + Answer.Reason, FHarness.Ask(dbgLaunch,
    EncodeDebugLaunch(Launch), Answer) and (Answer.Outcome = dbgOk));
  repeat
    AssertTrue('it stops', FHarness.NextEvent(Answer));
  until Answer.Event = dbeStopped;
  AssertTrue(DecodeDebugStop(Answer.Payload, Stop, Reason));
  if FFirstLine <> '' then
    AssertEquals('on the first line', StopLine(FFirstLine), Stop.Line)
  else
    AssertEquals('on the line', StopLine, Stop.Line);
end;

procedure TDebugValueCase.GoOnToTheLine;
var
  Answer: TTyDebugResponse;
begin
  AssertTrue(FHarness.Ask(dbgContinue, '', Answer));
  repeat
    AssertTrue('it stops again', FHarness.NextEvent(Answer));
  until Answer.Event in [dbeStopped, dbeExited];
  AssertTrue('at the next line', Answer.Event = dbeStopped);
end;

function TDebugValueCase.Lines(AVerb: TTyDebugVerb;
  const APayload: string): TTyDebugLines;
var
  Answer: TTyDebugResponse;
  Reason: string;
begin
  AssertTrue('it is answered: ' + APayload, FHarness.Ask(AVerb, APayload,
    Answer, FFrame));
  AssertTrue(APayload + ': ' + Answer.Reason, Answer.Outcome = dbgOk);
  AssertTrue(Reason, DecodeDebugLines(Answer.Payload, Result, Reason));
end;

function TDebugValueCase.Named(const ALines: TTyDebugLines;
  const AName: string): TTyDebugVariable;
begin
  for Result in ALines.Lines do
    if SameText(Result.Name, AName) then
      Exit;
  Result := Default(TTyDebugVariable);
  Fail('there is a line ' + AName + ' among ' + Names(ALines));
end;

function TDebugValueCase.Names(const ALines: TTyDebugLines): string;
var
  Line: TTyDebugVariable;
begin
  Result := '';
  for Line in ALines.Lines do
    Result := Result + Line.Name + ' ';
  Result := Trim(Result);
end;

function TDebugValueCase.Local(const AName: string): TTyDebugVariable;
begin
  Result := Named(Lines(dbgVariables, ''), AName);
end;

function TDebugValueCase.Open(
  const ALine: TTyDebugVariable): TTyDebugLines;
var
  Opening: TTyDebugOpening;
begin
  AssertTrue(ALine.Name + ' can be opened', ALine.Number > 0);
  Opening := Default(TTyDebugOpening);
  Opening.Number := ALine.Number;
  Result := Lines(dbgOpen, EncodeDebugOpening(Opening));
end;

function TDebugValueCase.Properties(
  const ALine: TTyDebugVariable): TTyDebugVariable;
begin
  Result := Named(Open(ALine), 'Properties');
  AssertTrue(Result.Kind = dlkProperties);
end;

function TDebugValueCase.Read(const ALine: TTyDebugVariable;
  const ANames: array of string; AAgain: Boolean): string;
var
  All, Found: TTyDebugLines;
  Index, Place: Integer;
  Opening: TTyDebugOpening;
begin
  All := Open(ALine);
  Opening := Default(TTyDebugOpening);
  Opening.Number := ALine.Number;
  Opening.Again := AAgain;
  SetLength(Opening.Chosen, Length(ANames));
  for Place := 0 to High(ANames) do
  begin
    Opening.Chosen[Place] := -1;
    for Index := 0 to High(All.Lines) do
      if SameText(All.Lines[Index].Name, ANames[Place]) then
        Opening.Chosen[Place] := Index;
    AssertTrue(ANames[Place] + ' is among ' + Names(All),
      Opening.Chosen[Place] >= 0);
  end;
  Found := Lines(dbgRead, EncodeDebugOpening(Opening));
  AssertEquals('one line for each', Length(ANames), Length(Found.Lines));
  Result := '';
  for Index := 0 to High(Found.Lines) do
    Result := Result + Found.Lines[Index].Name + '=' +
      Found.Lines[Index].Value + '|';
end;

function TDebugValueCase.Ask(const AExpression: string; AReads, ACalls,
  AWhole: Boolean): TTyDebugLines;
var
  Question: TTyDebugQuestion;
begin
  Question := Default(TTyDebugQuestion);
  Question.Expression := AExpression;
  Question.Reads := AReads;
  Question.Calls := ACalls;
  Question.Whole := AWhole;
  Result := Lines(dbgEvaluate, EncodeDebugQuestion(Question));
end;

function TDebugValueCase.Asked(const AExpression: string; AReads,
  ACalls: Boolean): string;
var
  Answer: TTyDebugResponse;
  Question: TTyDebugQuestion;
  Reason: string;
  Value: TTyDebugValue;
begin
  Question := Default(TTyDebugQuestion);
  Question.Expression := AExpression;
  Question.Reads := AReads;
  Question.Calls := ACalls;
  AssertTrue('it is answered', FHarness.Ask(dbgEvaluate,
    EncodeDebugQuestion(Question), Answer, FFrame));
  if Answer.Outcome <> dbgOk then
    Exit('refused: ' + Answer.Reason);
  DecodeDebugValue(Answer.Payload, Value, Reason);
  Result := Value.Value;
end;

procedure TDebugValueCase.Declare;
var
  Answer: TTyDebugResponse;
  Declared: TTyDebugDeclarations;

  procedure Add(AClass: Integer; const AName, AType, AReader: string;
    AIsIndexed: Boolean = False);
  var
    Added: TTyDebugProperty;
  begin
    Added.Name := AName;
    Added.TypeName := AType;
    Added.Reader := AReader;
    Added.IsIndexed := AIsIndexed;
    Declared[AClass].Properties := Concat(Declared[AClass].Properties,
      [Added]);
  end;

begin
  Declared := nil;
  SetLength(Declared, 4);
  Declared[0].ClassName_ := 'TShape';
  Declared[1].ClassName_ := 'TSquare';
  Declared[2].ClassName_ := 'TInterfacedObject';
  Declared[3].ClassName_ := 'TObject';
  Add(0, 'Area', 'Integer', 'GetArea');
  Add(0, 'Bad', 'Integer', 'GetBad');
  Add(0, 'Items', 'Integer', 'GetItem', True);
  Add(0, 'Name', 'string', 'FName');
  Add(0, 'Partner', 'TShape', 'GetPartner');
  Add(0, 'Sixth', 'Integer', 'GetIndexed(6)');
  Add(0, 'Stuck', 'Integer', 'GetStuck');
  Add(1, 'Hidden', 'Integer', 'FCount');
  AssertTrue(FHarness.Ask(dbgDeclared, EncodeDebugDeclarations(Declared),
    Answer) and (Answer.Outcome = dbgOk));
end;

procedure TDebugValueTests.EachKindOfLocalSaysWhatItIs;
var
  All: TTyDebugLines;

  procedure Is_(const AName, AValue, AType: string; AOpens,
    AChanges: Boolean);
  var
    Line: TTyDebugVariable;
  begin
    Line := Named(All, AName);
    AssertEquals('the value of ' + AName, AValue, Line.Value);
    AssertEquals('the type of ' + AName, AType, Line.TypeName);
    AssertEquals(AName + ' opens', AOpens, Line.Number > 0);
    AssertEquals(AName + ' can be changed', AChanges, Line.CanChange);
    AssertEquals(AName + ' has a name', AName, Line.Expression);
    AssertFalse(Line.Failed or Line.Waits);
  end;

begin
  StopInside;
  All := Lines(dbgVariables, '');
  Is_('Sender', '{TSquare}', 'TObject', True, False);
  Is_('AShape', '{TSquare}', 'TShape', True, False);
  AssertTrue('a parameter', Named(All, 'Sender').IsParameter);
  Is_('Any', '12', 'Variant', False, False);
  Is_('Empty', 'nil', 'TStringList', False, False);
  Is_('Place', '(X: 7; Y: 8)', 'TPlace', True, False);
  Is_('Labelled', '{TSquare}', 'ILabelled', True, False);
  Is_('Line', '''a line''', 'AnsiString', False, False);
  Is_('Short', '''short''', '{string}', False, False);
  Is_('Turn', '299', 'LongInt', False, True);
  AssertEquals('{TShape}', '(' + '0, 0, 0, 0, 0, 0, ...' + ') 250 items',
    Named(All, 'Many').Value);
  AssertEquals('({TSquare}, nil) 2 items', Named(All, 'Shapes').Value);
  AssertTrue('an address', Pos('$', Named(All, 'Found').Value) = 1);
  AssertTrue('of something', Named(All, 'Found').Number > 0);
  AssertTrue(Pos('$', Named(All, 'Loose').Value) = 1);
  AssertEquals('of nobody knows what', 0, Named(All, 'Loose').Number);
end;

procedure TDebugValueTests.AnObjectIsShownAsWhatItIs;
var
  Line: TTyDebugVariable;
begin
  StopInside;
  Line := Local('Sender');
  AssertEquals('TSquare', Line.RealType);
  AssertEquals('TShape TInterfacedObject TObject', string.Join(' ',
    Line.Ancestors));
  AssertEquals('also behind an interface', 'TSquare',
    Local('Labelled').RealType);
  AssertEquals('and as an element', 'TSquare', Named(Open(Local('Shapes')),
    '[0]').RealType);
end;

procedure TDebugValueTests.AnObjectOpensLevelByLevel;
var
  First, Second, Third: TTyDebugLines;
begin
  StopInside;
  First := Open(Local('Sender'));
  AssertEquals('Properties FCount FEdge TShape', Names(First));
  AssertEquals('its own field', '77', Named(First, 'FCount').Value);
  AssertEquals('TSquare(Sender).FEdge', Named(First, 'FEdge').Expression);
  AssertEquals('which is an expression', '4', Asked(
    'TSquare(Sender).FEdge'));
  AssertTrue('of the ancestor', Named(First, 'TShape').Kind = dlkInherited);
  Second := Open(Named(First, 'TShape'));
  AssertEquals('FCount FName FNext FOnMove FPlace FShade FShades Notes ' +
    'TInterfacedObject', Names(Second));
  AssertEquals('''whole''', Named(Second, 'FName').Value);
  AssertEquals('nil', Named(Second, 'FNext').Value);
  AssertEquals('shDark', Named(Second, 'FShade').Value);
  AssertEquals('[shLight, shBlack]', Named(Second, 'FShades').Value);
  AssertEquals('{TStringList}', Named(Second, 'Notes').Value);
  Third := Open(Named(Second, 'TInterfacedObject'));
  AssertTrue(Names(Third), Pos('frefcount', LowerCase(Names(Third))) > 0);
  AssertTrue('an object inside opens too', Length(Open(Named(Second,
    'Notes')).Lines) > 1);
end;

procedure TDebugValueTests.AFieldOfOneNameInTwoClassesIsTold;
var
  First, Second: TTyDebugLines;
begin
  StopInside;
  First := Open(Local('AShape'));
  Second := Open(Named(First, 'TShape'));
  AssertEquals('77', Asked(Named(First, 'FCount').Expression));
  AssertEquals(Named(Second, 'FCount').Expression, '3',
    Asked(Named(Second, 'FCount').Expression));
end;

procedure TDebugValueTests.ARecordAPointerAndAnEventOpen;
var
  Fields: TTyDebugLines;
begin
  StopInside;
  Fields := Open(Local('Place'));
  AssertEquals('X Y', Names(Fields));
  AssertEquals('8', Named(Fields, 'Y').Value);
  AssertEquals('Place.Y', Named(Fields, 'Y').Expression);
  AssertTrue(Named(Fields, 'Y').CanChange);
  Fields := Open(Local('Found'));
  AssertEquals('what it points to', 'X Y', Names(Fields));
  AssertEquals('7', Asked(Named(Fields, 'X').Expression));
  Fields := Open(Named(Open(Local('Sender')), 'TShape'));
  AssertEquals('TShape.Move', Named(Fields, 'FOnMove').Value);
  AssertEquals('{TSquare}', Named(Open(Named(Fields, 'FOnMove')),
    'Self').Value);
end;

procedure TDebugValueTests.ArraysOpenInHundreds;
var
  Groups, Rows: TTyDebugLines;
begin
  StopInside;
  AssertEquals(250, Local('Many').Count);
  Groups := Open(Local('Many'));
  AssertEquals('[0..99] [100..199] [200..249]', Names(Groups));
  AssertTrue(Groups.Lines[0].Kind = dlkElements);
  Rows := Open(Groups.Lines[2]);
  AssertEquals(50, Length(Rows.Lines));
  AssertEquals('9', Named(Rows, '[249]').Value);
  AssertEquals('9', Asked(Named(Rows, '[249]').Expression));
  Rows := Open(Local('Grid'));
  AssertEquals('[0] [1]', Names(Rows));
  Rows := Open(Rows.Lines[1]);
  AssertEquals('5', Named(Rows, '[2]').Value);
  AssertEquals('5', Asked(Named(Rows, '[2]').Expression));
end;

procedure TDebugValueTests.PropertiesAreListedOnce;
var
  All: TTyDebugLines;
  Group: TTyDebugVariable;
begin
  StopInside;
  Group := Properties(Local('Sender'));
  AssertEquals('those of the program itself', 'Caption Count Edge Fifth ' +
    'Half Hidden Name Next OnMove RefCount Shade Shades Spot Veiled Wide',
    Names(Open(Group)));
  AssertEquals('and how many', 15, Group.Count);
  All := Open(Local('Sender'));
  AssertEquals('the classes nobody told about', 'TSquare TShape ' +
    'TInterfacedObject TObject', All.Unknown[0].Name + ' ' +
    All.Unknown[1].Name + ' ' + All.Unknown[2].Name + ' ' +
    All.Unknown[3].Name);
  AssertEquals('with their units', 'shapes', LowerCase(
    All.Unknown[1].UnitName_));
  Declare;
  All := Open(Local('Sender'));
  AssertEquals('none is left', 0, Length(All.Unknown));
  AssertEquals('Area Bad Caption Count Edge Fifth Half Hidden Items[...] ' +
    'Name Next OnMove Partner RefCount Shade Shades Sixth Spot Stuck ' +
    'Veiled Wide',
    Names(Open(Named(All, 'Properties'))));
end;

procedure TDebugValueTests.PropertiesThatNeedNoCallAreThereAtOnce;
var
  All: TTyDebugLines;
begin
  StopInside;
  Declare;
  All := Open(Properties(Local('Sender')));
  AssertEquals('3', Named(All, 'Count').Value);
  AssertEquals('77', Named(All, 'Hidden').Value);
  AssertEquals('''whole''', Named(All, 'Name').Value);
  AssertEquals('shDark', Named(All, 'Shade').Value);
  AssertEquals('TShape.Move', Named(All, 'OnMove').Value);
  AssertTrue('a property', Named(All, 'Count').Kind = dlkProperty);
  AssertEquals('Sender.Count', Named(All, 'Count').Expression);
  AssertFalse('is not written', Named(All, 'Count').CanChange);
  AssertTrue('one with a function waits', Named(All, 'Caption').Waits);
  AssertEquals('...', Named(All, 'Caption').Value);
  AssertFalse('an indexed one is not read', Named(All,
    'Items[...]').Waits);
end;

procedure TDebugValueTests.PropertiesAreReadThroughTheirFunctions;
var
  Group: TTyDebugVariable;
begin
  StopInside;
  Group := Properties(Local('Sender'));
  AssertEquals('Caption=''whole 3''|Fifth=50|Veiled=True|Next=nil|',
    Read(Group, ['Caption', 'Fifth', 'Veiled', 'Next']));
  AssertEquals('Wide=''whole wide''|', Read(Group, ['Wide']));
  if SysUtils.GetEnvironmentVariable(CompilerVariable) = '' then
    AssertEquals('Half=1.5|', Read(Group, ['Half']))
  else
    AssertEquals('Half=cannot be read|', Read(Group, ['Half']));
  AssertEquals('the program is as it was', '299', Local('Turn').Value);
end;

procedure TDebugValueTests.DeclaredPropertiesAreReadToo;
begin
  StopInside;
  Declare;
  AssertEquals('the function of the real class', 'Area=16|',
    Read(Properties(Local('Sender')), ['Area']));
end;

procedure TDebugValueTests.APropertyThatRaisesSaysSo;
begin
  StopInside;
  Declare;
  AssertEquals('Bad=raised an exception|Area=16|',
    Read(Properties(Local('Sender')), ['Bad', 'Area']));
  AssertEquals('299', Local('Turn').Value);
end;

procedure TDebugValueTests.APropertyThatHangsIsGivenUp;
var
  Began: QWord;
  Group: TTyDebugVariable;
begin
  StopInside;
  Declare;
  Group := Properties(Local('Sender'));
  Began := GetTickCount64;
  AssertEquals('the next one waits for another turn',
    'Stuck=did not answer in 1 s|Area=...|', Read(Group, ['Stuck',
    'Area']));
  AssertTrue('after a second: ' + IntToStr(GetTickCount64 - Began),
    GetTickCount64 - Began < 5000);
  AssertEquals('the program is as it was', '299', Local('Turn').Value);
  AssertEquals('and answers again', 'Area=16|', Read(Group, ['Area']));
  Began := GetTickCount64;
  AssertEquals('Stuck=did not answer in 1 s|', Read(Group, ['Stuck']));
  AssertTrue('without trying again: ' + IntToStr(GetTickCount64 - Began),
    GetTickCount64 - Began < 900);
end;

procedure TDebugValueTests.TheProgramGoesOnAfterAHangingProperty;
var
  Answer: TTyDebugResponse;
  Reason: string;
  Stop: TTyDebugStop;
begin
  StopInside;
  Declare;
  Read(Properties(Local('Sender')), ['Stuck']);
  FHarness.Ask(dbgStepOver, '', Answer);
  AssertTrue('it steps', FHarness.NextEvent(Answer));
  AssertTrue(DecodeDebugStop(Answer.Payload, Stop, Reason));
  AssertEquals('to the next line', StopLine + 1, Stop.Line);
  FHarness.Ask(dbgContinue, '', Answer);
  AssertTrue('it ends', FHarness.NextEvent(Answer));
  AssertTrue(Answer.Event = dbeExited);
  Reason := ReadTestFile(IncludeTrailingPathDelimiter(FRoot) + 'out.txt');
  AssertTrue('as without a debugger: ' + Reason, Pos('looked 16 whole 299 ' +
    '102 50 149.5 TRUE 598 299', Reason) > 0);
end;

procedure TDebugValueTests.ExpressionsReadProperties;
begin
  StopInside;
  Declare;
  AssertEquals('''whole 3''', Asked('TSquare(Sender).Caption'));
  AssertEquals('without a cast', '''whole 3''', Asked('Sender.Caption'));
  AssertEquals('16', Asked('Sender.Area'));
  AssertEquals('102', Asked('AShape.Items[2]'));
  AssertEquals('in a sum', '18', Asked('Sender.Area + 2'));
  AssertEquals('True', Asked('(Sender.Area > 10) and (Turn = 299)'));
  AssertEquals('of an element', '16', Asked('Shapes[0].Area'));
  AssertEquals('a field of the real class', '4', Asked('Sender.FEdge'));
  AssertEquals('refused: did not answer in 1 s', Asked('Sender.Stuck'));
  AssertTrue(Asked('Sender.Nothing'), Pos('refused: ',
    Asked('Sender.Nothing')) = 1);
  AssertEquals('Sender.Caption', Ask('Sender.Caption').Lines[0].Name);
end;

procedure TDebugValueTests.NothingIsCalledUnasked;
begin
  StopInside;
  Declare;
  AssertTrue('a property waits', Ask('Sender.Caption', False).Lines[
    0].Waits);
  AssertTrue('so does a function', Ask('AShape.Scaled(2)').Lines[0].Waits);
  AssertTrue('also inside something longer', Ask(
    'AShape.Scaled(2) + 1').Lines[0].Waits);
  AssertTrue('and with a cast', Ask(
    'TShape(Sender).Scaled(2)').Lines[0].Waits);
  AssertTrue('what does not exist is refused', Pos('refused: ',
    Asked('AShape.Nothing', True)) = 1);
end;

procedure TDebugValueTests.FunctionsAreCalledWhenWrittenOut;
begin
  StopInside;
  AssertEquals('6', Asked('AShape.Scaled(2)', True, True));
  AssertEquals('''shape whole''', Asked('AShape.Text()', True, True));
  AssertEquals('the virtual one', '16', Asked('AShape.GetArea()', True,
    True));
  AssertTrue(Asked('AShape.Text', True, True), Pos('AShape.Text()',
    Asked('AShape.Text', True, True)) > 0);
end;

procedure TDebugValueTests.AFormatFollowsAComma;
begin
  StopInside;
  AssertEquals('$12B', Asked('Turn, x'));
  AssertEquals('%100101011', Asked('Turn,b'));
  AssertEquals('299', Asked('Turn, d'));
  AssertEquals('5', Asked('Grid[1, 2]'));
  AssertEquals('7', Named(Open(Ask('@Place.X, 2').Lines[0]), '[0]').Value);
  AssertEquals('8', Named(Open(Ask('@Place.X, 2').Lines[0]), '[1]').Value);
end;

procedure TDebugValueTests.AValueIsViewedAsAnotherType;

  function Viewed(const AExpression, AType: string): TTyDebugVariable;
  var
    Question: TTyDebugQuestion;
  begin
    Question := Default(TTyDebugQuestion);
    Question.Expression := AExpression;
    Question.AsType := AType;
    Question.Reads := True;
    Result := Lines(dbgEvaluate, EncodeDebugQuestion(Question)).Lines[0];
  end;

var
  Answer: TTyDebugResponse;
  Line: TTyDebugVariable;
  Question: TTyDebugQuestion;
begin
  StopInside;
  Line := Viewed('Sender', 'TShape');
  AssertEquals('{TShape}', Line.Value);
  AssertEquals('from there on', 'Properties FCount FName FNext FOnMove ' +
    'FPlace FShade FShades Notes TInterfacedObject', Names(Open(Line)));
  AssertEquals('3', Named(Open(Line), 'FCount').Value);
  Line := Viewed('Sender', 'TStringList');
  AssertEquals('{TStringList} (not its class)', Line.Value);
  AssertTrue('without its properties', Pos('Properties',
    Names(Open(Line))) = 0);
  AssertEquals('an address', '{TSquare}', Viewed('Loose', 'TShape').Value);
  AssertEquals('X Y', Names(Open(Viewed('Pointer(@Place)', 'PPlace'))));
  AssertEquals('a number', 'shDark', Viewed('Turn - 298', 'TShade').Value);
  Question := Default(TTyDebugQuestion);
  Question.Expression := 'Sender';
  Question.AsType := 'TNothing';
  AssertTrue(FHarness.Ask(dbgEvaluate, EncodeDebugQuestion(Question),
    Answer));
  AssertEquals('there is no type TNothing.', Answer.Reason);
end;

procedure TDebugValueTests.ALongTextIsCutUnlessAskedFor;
var
  Shown: string;
begin
  StopInside;
  Shown := Local('Long').Value;
  AssertTrue('about 200 letters', Pos(DebugValueCutMarker, Shown) = 201);
  AssertEquals('and a sign that there is more', 200 + Length(
    DebugValueCutMarker), Length(Shown));
  AssertEquals('all of it when asked for', 302, Length(Ask('Long', True,
    False, True).Lines[0].Value));
end;

function TDebugValueTests.Assigned_(const AExpression,
  AValue: string): string;
var
  Answer: TTyDebugResponse;
begin
  AssertTrue('it is answered', FHarness.Ask(dbgSetValue,
    EncodeDebugAssignment(AExpression, AValue), Answer));
  Result := Answer.Reason;
end;

procedure TDebugValueTests.AnObjectBehindAnInterfaceHasItsOwnFields;
var
  Fields: TTyDebugLines;
begin
  StopInside;
  AssertEquals('77', Named(Open(Local('Labelled')), 'FCount').Value);
  Fields := Open(Named(Open(Named(Open(Local('Labelled')), 'TShape')),
    'FPlace'));
  AssertEquals('1', Named(Fields, 'X').Value);
  AssertEquals('2', Named(Fields, 'Y').Value);
  AssertEquals(Named(Fields, 'Y').Expression, '2', Asked(Named(Fields,
    'Y').Expression));
  AssertEquals('', Assigned_(Named(Fields, 'Y').Expression, '9'));
  AssertEquals('what is changed is the object''s', '9',
    Asked('AShape.FPlace.Y'));
end;

procedure TDebugValueTests.AnObjectBehindAPropertyOpens;
var
  All: TTyDebugLines;
  Field: TTyDebugVariable;
begin
  StopInside;
  Declare;
  AssertEquals('{TSquare}', Asked('Sender.Partner'));
  All := Open(Ask('Sender.Partner').Lines[0]);
  Field := Named(All, 'FEdge');
  AssertEquals('4', Field.Value);
  AssertEquals(Field.Expression, '4', Asked(Field.Expression));
  AssertTrue('it can be changed', Field.CanChange);
  AssertEquals('', Assigned_(Field.Expression, '5'));
  AssertEquals('5', Asked('Whole.FEdge'));
  AssertEquals('1', Named(Open(Named(Open(Named(All, 'TShape')),
    'FPlace')), 'X').Value);
end;

procedure TDebugValueTests.APropertyThatIsARecordOpens;
var
  Fields: TTyDebugLines;
begin
  StopInside;
  Declare;
  Fields := Open(Named(Open(Properties(Local('Sender'))), 'Spot'));
  AssertEquals('X Y', Names(Fields));
  AssertEquals('1', Named(Fields, 'X').Value);
  AssertEquals('Sender.Spot.X', Named(Fields, 'X').Expression);
  AssertEquals('1', Asked('Sender.Spot.X'));
  AssertTrue('an event too', Length(Open(Named(Open(Properties(
    Local('Sender'))), 'OnMove')).Lines) > 0);
end;

procedure TDebugValueTests.AnIndexReachesTheReadFunction;
begin
  StopInside;
  Declare;
  AssertEquals('Fifth=50|Sixth=60|', Read(Properties(Local('Sender')),
    ['Fifth', 'Sixth']));
end;

procedure TDebugValueTests.ASpecialisedClassShowsItsOwnFields;
var
  All: TTyDebugLines;
begin
  StopInside;
  All := Open(Local('Bag'));
  AssertTrue(Names(All), Pos('FSize FThing', Names(All)) > 0);
  AssertEquals('21', Named(All, 'FThing').Value);
end;

procedure TDebugValueTests.PropertiesAreReadWhereAnExceptionStopped;
var
  Answer: TTyDebugResponse;
  Reason: string;
  Stop: TTyDebugStop;
begin
  FArgument := 'trip';
  StopInside;
  Declare;
  AssertTrue(FHarness.Ask(dbgContinue, '', Answer));
  repeat
    AssertTrue('it stops again', FHarness.NextEvent(Answer));
  until Answer.Event in [dbeStopped, dbeExited];
  AssertTrue('at a stop', DecodeDebugStop(Answer.Payload, Stop, Reason));
  AssertEquals(Ord(dsrException), Ord(Stop.Reason));
  FFrame := 1;
  AssertEquals('{TSquare}', Asked('AShape'));
  AssertEquals('''whole 299''', Asked('AShape.Caption'));
  AssertEquals('16', Asked('AShape.Area'));
  AssertEquals('''shape whole''', Asked('AShape.Text()', True, True));
  FFrame := 0;
  AssertTrue(FHarness.Ask(dbgContinue, '', Answer));
  repeat
    AssertTrue('it goes on', FHarness.NextEvent(Answer));
  until Answer.Event in [dbeStopped, dbeExited];
  AssertEquals('to its end', Ord(dbeExited), Ord(Answer.Event));
end;

procedure TDebugValueTests.PropertiesAreReadInACallersFrame;
begin
  StopInside;
  Declare;
  FFrame := 1;
  AssertEquals('''whole 3''', Asked('Whole.Caption'));
  AssertEquals('16', Asked('Whole.Area'));
  AssertEquals('6', Asked('Whole.Scaled(2)', True, True));
  FFrame := 0;
  AssertEquals('the program is as it was', '299', Asked('Turn'));
end;

procedure TDebugValueTests.AnArrayThatGrowsIsSeenToGrow;
begin
  FFirstLine := 'Any := 12;';
  StopInside;
  AssertEquals('(no items)', Local('Many').Value);
  AssertEquals('(no items)', Asked('Many'));
  GoOnToTheLine;
  AssertEquals('(0, 0, 0, 0, 0, 0, ...) 250 items', Local('Many').Value);
  AssertEquals(3, Length(Open(Local('Many')).Lines));
  AssertEquals('an object made since', '21', Asked('Bag.FThing'));
end;

procedure TDebugValueTests.AFormattedValueCanBeChanged;
begin
  StopInside;
  AssertEquals('as wide as its type', '$FFFE', Asked('Below, x'));
  AssertEquals('', Assigned_('Below, x', '16'));
  AssertEquals('$10', Asked('Below, x'));
end;

procedure TDebugValueTests.WhatWaitsForAStepIsLetGo;
var
  Answer: TTyDebugResponse;
  First, Second, Step: Int64;
  Question: TTyDebugQuestion;
begin
  StopInside;
  Declare;
  Question := Default(TTyDebugQuestion);
  Question.Expression := 'AShape.GetStuck()';
  Question.Calls := True;
  First := FHarness.Send(dbgEvaluate, EncodeDebugQuestion(Question));
  Question.Expression := 'AShape.GetStuck() + 1';
  Second := FHarness.Send(dbgEvaluate, EncodeDebugQuestion(Question));
  Step := FHarness.Send(dbgStepOver, '');
  AssertTrue(FHarness.Answer(First, Answer));
  AssertTrue(FHarness.Answer(Second, Answer));
  AssertEquals('the program goes on.', Answer.Reason);
  AssertTrue(FHarness.Answer(Step, Answer) and (Answer.Outcome = dbgOk));
end;

procedure TDebugValueTests.NumbersEndWithTheStop;
var
  Answer: TTyDebugResponse;
  Line: TTyDebugVariable;
  Opening: TTyDebugOpening;
begin
  StopInside;
  Line := Local('Place');
  FHarness.Ask(dbgStepOver, '', Answer);
  AssertTrue(FHarness.NextEvent(Answer));
  Opening := Default(TTyDebugOpening);
  Opening.Number := Line.Number;
  AssertTrue(FHarness.Ask(dbgOpen, EncodeDebugOpening(Opening), Answer));
  AssertTrue('an old number opens nothing', Answer.Outcome <> dbgOk);
end;

function TDebugOldFormatTests.DebugFormat: string;
begin
  Result := '-gw2';
end;

procedure TDebugOldFormatTests.TextsAreTextsAndNotAddresses;
var
  All: TTyDebugLines;
begin
  StopInside;
  AssertEquals('''a line''', Local('Line').Value);
  AssertEquals('nothing is inside a text', 0, Local('Line').Number);
  AssertEquals('''broad''', Local('Broad').Value);
  AssertEquals('''tale''', Local('Tale').Value);
  AssertEquals('''short''', Local('Short').Value);
  AssertTrue(Local('Raw').Value, Pos(' ''a line''', Local('Raw').Value) > 0);
  AssertTrue(Local('Title').Value, Pos('''title''',
    Local('Title').Value) > 0);
  AssertEquals('''shape whole''', Asked('AShape.Text()', True, True));
  All := Open(Named(Open(Local('Sender')), 'TShape'));
  AssertEquals('''whole''', Named(All, 'FName').Value);
end;

procedure TDebugOldFormatTests.ObjectsOpenAndAreRead;
begin
  StopInside;
  Declare;
  AssertEquals('{TSquare}', Local('Sender').Value);
  AssertEquals('77', Named(Open(Local('Sender')), 'FCount').Value);
  AssertEquals('''whole 3''', Asked('Sender.Caption'));
  AssertEquals('16', Asked('AShape.Area'));
  AssertEquals('8', Asked('TSquare(Sender).Edge * 2'));
end;

initialization
  CompiledObjects := TStringList.Create;
  RegisterTest(TDebugOldFormatTests);
  RegisterTest(TDebugValueTests);

finalization
  RemoveObjects;

end.
