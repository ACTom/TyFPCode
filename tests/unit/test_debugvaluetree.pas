unit test_debugvaluetree;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.protocol,
  tyfpcode.debug.payload, tyfpcode.debug.valuetree;

type
  TFakeValues = class(TInterfacedObject, ITyValueSource)
  private
    FAnswers: array of TTyDebugLines;
    FReasons: TStringArray;
    FStates: array of TTyAnswerState;
  public
    Asked: TStringList;
    MayRead: Boolean;
    constructor Create;
    destructor Destroy; override;
    function AskValues(AVerb: TTyDebugVerb; const APayload: string;
      AFrame: Integer): Int64;
    function TakeValues(ACorrelation: Int64; out ALines: TTyDebugLines;
      out AReason: string): TTyAnswerState;
    function MayReadProperties: Boolean;
    procedure Answer(ACorrelation: Integer; const ALines: string;
      const AUnknown: string = '');
    procedure Refuse(ACorrelation: Integer; const AReason: string;
      const AUnknown: string = '');
  end;

  TDebugValueTreeTests = class(TTestCase)
  private
    FFake: TFakeValues;
    FSource: ITyValueSource;
    FTree: TTyValueTree;
    function Find(const APath: string): Integer;
    function Shown: string;
    procedure Next(const AAsked: string);
    procedure SeeAll;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheLocalsAreAskedForAtAStop;
    procedure AnOpenedValueAsksForWhatIsInside;
    procedure WhatWasOpenOpensAgainAtTheNextStop;
    procedure EachRoutineKeepsWhatIsOpenInIt;
    procedure AChangedValueIsMarked;
    procedure LinesKeepTheirNodes;
    procedure PropertiesInSightAreReadInTurn;
    procedure WithoutLeaveOnlyAChosenPropertyIsRead;
    procedure AReadPropertyKeepsItsValueUntilTheNextAnswer;
    procedure AHiddenTreeAsksNothing;
    procedure ARunningProgramIsAskedNothing;
    procedure WatchesKeepTheirPlaces;
    procedure ARefusedWatchSaysWhy;
    procedure AWatchedCallWaitsToBeAskedForAgain;
    procedure UnknownClassesAreToldAndThenAskedAgain;
    procedure AWatchWaitsForTheNamesItNeeds;
    procedure AViewedTypeIsAskedForEachTime;
    procedure AFrameWithoutValuesSaysWhy;
    procedure ARefusedReadIsNotRepeated;
    procedure AnotherFrameMarksNothingAsChanged;
    procedure AnotherThreadMarksNothingAsChanged;
    procedure WhatWasForgottenIsKnownByItsGeneration;
  end;

implementation

constructor TFakeValues.Create;
begin
  inherited Create;
  Asked := TStringList.Create;
  MayRead := True;
end;

destructor TFakeValues.Destroy;
begin
  Asked.Free;
  inherited Destroy;
end;

function TFakeValues.AskValues(AVerb: TTyDebugVerb; const APayload: string;
  AFrame: Integer): Int64;
var
  Index: Integer;
  Opening: TTyDebugOpening;
  Question: TTyDebugQuestion;
  Reason, Text: string;
begin
  Text := DebugVerbName(AVerb);
  case AVerb of
    dbgOpen, dbgRead:
      begin
        DecodeDebugOpening(APayload, Opening, Reason);
        Text := Text + ' ' + IntToStr(Opening.Number);
        for Index in Opening.Chosen do
          Text := Text + ' .' + IntToStr(Index);
        if Opening.Again then
          Text := Text + ' again';
      end;
    dbgEvaluate:
      begin
        DecodeDebugQuestion(APayload, Question, Reason);
        Text := Text + ' ' + Question.Expression;
        if Question.AsType <> '' then
          Text := Text + ' as ' + Question.AsType;
        if Question.Calls then
          Text := Text + ' calls';
      end;
  end;
  if AFrame <> 0 then
    Text := Text + ' in ' + IntToStr(AFrame);
  Asked.Add(Text);
  SetLength(FAnswers, Asked.Count);
  SetLength(FReasons, Asked.Count);
  SetLength(FStates, Asked.Count);
  FStates[High(FStates)] := tasWaiting;
  Result := Asked.Count;
end;

function TFakeValues.TakeValues(ACorrelation: Int64;
  out ALines: TTyDebugLines; out AReason: string): TTyAnswerState;
begin
  ALines := FAnswers[ACorrelation - 1];
  AReason := FReasons[ACorrelation - 1];
  Result := FStates[ACorrelation - 1];
end;

function TFakeValues.MayReadProperties: Boolean;
begin
  Result := MayRead;
end;

function UnknownOf(const AText: string): TTyDebugClasses;
begin
  Result := nil;
  if AText = '' then
    Exit;
  SetLength(Result, 1);
  Result[0].Name := AText;
end;

procedure TFakeValues.Answer(ACorrelation: Integer; const ALines,
  AUnknown: string);
var
  Index: Integer;
  Parts, Texts: TStringArray;
begin
  Texts := ALines.Split(['|'], TStringSplitOptions.ExcludeEmpty);
  SetLength(FAnswers[ACorrelation - 1].Lines, Length(Texts));
  for Index := 0 to High(Texts) do
  begin
    Parts := Texts[Index].Split(['=', '#']);
    FAnswers[ACorrelation - 1].Lines[Index].Name := Parts[0];
    FAnswers[ACorrelation - 1].Lines[Index].Expression := Parts[0];
    FAnswers[ACorrelation - 1].Lines[Index].Value := Parts[1];
    FAnswers[ACorrelation - 1].Lines[Index].Waits := Parts[1] = '...';
    if Length(Parts) > 2 then
      FAnswers[ACorrelation - 1].Lines[Index].Number := StrToInt(Parts[2]);
  end;
  FAnswers[ACorrelation - 1].Unknown := UnknownOf(AUnknown);
  FStates[ACorrelation - 1] := tasHere;
end;

procedure TFakeValues.Refuse(ACorrelation: Integer; const AReason,
  AUnknown: string);
begin
  FReasons[ACorrelation - 1] := AReason;
  FAnswers[ACorrelation - 1].Unknown := UnknownOf(AUnknown);
  FStates[ACorrelation - 1] := tasRefused;
end;

procedure TDebugValueTreeTests.SetUp;
begin
  inherited SetUp;
  FFake := TFakeValues.Create;
  FSource := FFake;
  FTree := TTyValueTree.Create(FSource);
end;

procedure TDebugValueTreeTests.TearDown;
begin
  FTree.Free;
  FSource := nil;
  inherited TearDown;
end;

function TDebugValueTreeTests.Shown: string;

  procedure Add(const ANodes: TTyNodeIds; const AIndent: string);
  var
    Index: Integer;
  begin
    for Index in ANodes do
    begin
      Result := Result + AIndent + FTree.Node(Index).Line.Name + '=' +
        FTree.Node(Index).Line.Value;
      if FTree.Node(Index).HasChanged then
        Result := Result + '!';
      if not FTree.Node(Index).IsFresh then
        Result := Result + '?';
      Result := Result + '|';
      if FTree.Node(Index).IsOpen then
        Add(FTree.Node(Index).Children, AIndent + '>');
    end;
  end;

begin
  Result := '';
  Add(FTree.Roots, '');
end;

function TDebugValueTreeTests.Find(const APath: string): Integer;
var
  Index: Integer;
  Level: TTyNodeIds;
  Name: string;
begin
  Result := RootNode;
  Level := FTree.Roots;
  for Name in APath.Split(['/']) do
  begin
    Result := RootNode;
    for Index in Level do
      if FTree.Node(Index).Line.Name = Name then
        Result := Index;
    AssertTrue(APath + ' is in ' + Shown, Result <> RootNode);
    Level := FTree.Node(Result).Children;
  end;
end;

procedure TDebugValueTreeTests.Next(const AAsked: string);
begin
  FFake.Asked.Clear;
  FTree.Poll;
  AssertEquals(AAsked, string.Join('|', FFake.Asked.ToStringArray));
end;

procedure TDebugValueTreeTests.SeeAll;
var
  Seen: TTyNodeIds;

  procedure Add(const ANodes: TTyNodeIds);
  var
    Index: Integer;
  begin
    for Index in ANodes do
    begin
      Seen := Concat(Seen, [Index]);
      if FTree.Node(Index).IsOpen then
        Add(FTree.Node(Index).Children);
    end;
  end;

begin
  Seen := nil;
  Add(FTree.Roots);
  FTree.SetSight(Seen);
end;

procedure TDebugValueTreeTests.TheLocalsAreAskedForAtAStop;
begin
  FTree.Poll;
  AssertEquals('nothing before a stop', 0, FFake.Asked.Count);
  FTree.Stop('Work', 2);
  Next('variables in 2');
  FTree.Poll;
  AssertEquals('and only once', 1, FFake.Asked.Count);
  FFake.Answer(1, 'A=1|B=2');
  FTree.Poll;
  AssertEquals('A=1|B=2|', Shown);
end;

procedure TDebugValueTreeTests.AnOpenedValueAsksForWhatIsInside;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'A={T}#7|B=2');
  FTree.Poll;
  AssertTrue(FTree.CanOpen(Find('A')));
  AssertFalse(FTree.CanOpen(Find('B')));
  FTree.Open(Find('A'), True);
  FTree.Poll;
  AssertEquals('open 7', FFake.Asked[1]);
  FFake.Answer(2, 'X=1|Y=2');
  FTree.Poll;
  AssertEquals('A={T}|>X=1|>Y=2|B=2|', Shown);
  FTree.Open(Find('A'), False);
  AssertEquals('A={T}|B=2|', Shown);
end;

procedure TDebugValueTreeTests.WhatWasOpenOpensAgainAtTheNextStop;
begin
  AnOpenedValueAsksForWhatIsInside;
  FTree.Open(Find('A'), True);
  FTree.Stop('Work', 0);
  AssertEquals('the old values are grey', 'A={T}?|>X=1?|>Y=2?|B=2?|',
    Shown);
  FTree.Poll;
  AssertEquals('variables', FFake.Asked[2]);
  FFake.Answer(3, 'A={T}#9|B=2');
  FTree.Poll;
  AssertEquals('with its new number', 'open 9', FFake.Asked[3]);
  FFake.Answer(4, 'X=1|Y=2');
  FTree.Poll;
  AssertEquals('A={T}|>X=1|>Y=2|B=2|', Shown);
end;

procedure TDebugValueTreeTests.EachRoutineKeepsWhatIsOpenInIt;
begin
  AnOpenedValueAsksForWhatIsInside;
  FTree.Open(Find('A'), True);
  FTree.Stop('Other', 0);
  FTree.Poll;
  FFake.Answer(3, 'A={T}#3');
  FTree.Poll;
  AssertEquals('closed in another routine', 'A={T}|', Shown);
  AssertEquals(3, FFake.Asked.Count);
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(4, 'A={T}#4|B=2');
  FTree.Poll;
  AssertEquals('open in this one', 'open 4', FFake.Asked[4]);
end;

procedure TDebugValueTreeTests.AChangedValueIsMarked;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'A=1|B=2');
  FTree.Poll;
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(2, 'A=1|B=3|C=4');
  FTree.Poll;
  AssertEquals('a new one is no change', 'A=1|B=3!|C=4|', Shown);
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(3, 'A=1|B=3|C=5');
  FTree.Poll;
  AssertEquals('A=1|B=3|C=5!|', Shown);
end;

procedure TDebugValueTreeTests.LinesKeepTheirNodes;
var
  Kept, Shapes: Integer;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'A=1|B=2');
  FTree.Poll;
  Kept := Find('B');
  Shapes := FTree.Shapes;
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(2, 'A=1|B=3');
  FTree.Poll;
  AssertEquals('the same node', Kept, Find('B'));
  AssertEquals('in the same shape', Shapes, FTree.Shapes);
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(3, 'C=1|B=3');
  FTree.Poll;
  AssertEquals('also behind a new one', Kept, Find('B'));
  AssertTrue('which is another shape', Shapes <> FTree.Shapes);
end;

procedure TDebugValueTreeTests.PropertiesInSightAreReadInTurn;
var
  Index: Integer;
  Text: string;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'P=2#5');
  FTree.Poll;
  FTree.Open(Find('P'), True);
  FTree.Poll;
  Text := 'Plain=1';
  for Index := 1 to 12 do
    Text := Text + '|G' + IntToStr(Index) + '=...';
  FFake.Answer(2, Text);
  FTree.Poll;
  AssertEquals('none is in sight', 2, FFake.Asked.Count);
  SeeAll;
  FTree.Poll;
  AssertEquals('ten at once', 'read 5 .1 .2 .3 .4 .5 .6 .7 .8 .9 .10',
    FFake.Asked[2]);
  FTree.Poll;
  AssertEquals('one after the other', 3, FFake.Asked.Count);
  FFake.Answer(3, 'G1=a|G2=b|G3=...|G4=d|G5=e|G6=f|G7=g|G8=h|G9=i|G10=j');
  FTree.Poll;
  AssertEquals('those that wait still, and the rest', 'read 5 .3 .11 .12',
    FFake.Asked[3]);
  AssertEquals('a', FTree.Node(Find('P/G1')).Line.Value);
end;

procedure TDebugValueTreeTests.WithoutLeaveOnlyAChosenPropertyIsRead;
begin
  FFake.MayRead := False;
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'P=2#5');
  FTree.Poll;
  FTree.Open(Find('P'), True);
  FTree.Poll;
  FFake.Answer(2, 'G=...|H=...');
  FTree.Poll;
  SeeAll;
  FTree.Poll;
  AssertEquals(2, FFake.Asked.Count);
  FTree.ReadNow(Find('P/H'));
  FTree.Poll;
  AssertEquals('read 5 .1 again', FFake.Asked[2]);
  FFake.Answer(3, 'H=8');
  FTree.Poll;
  AssertEquals('P=2|>G=...?|>H=8|', Shown);
end;

procedure TDebugValueTreeTests.AReadPropertyKeepsItsValueUntilTheNextAnswer;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'P=2#5');
  FTree.Poll;
  FTree.Open(Find('P'), True);
  FTree.Poll;
  FFake.Answer(2, 'G=...');
  FTree.Poll;
  SeeAll;
  FTree.Poll;
  FFake.Answer(3, 'G=8');
  FTree.Poll;
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(4, 'P=2#6');
  FTree.Poll;
  FFake.Answer(5, 'G=...');
  FTree.Poll;
  AssertEquals('no dots between two values', 'P=2|>G=8?|', Shown);
  AssertEquals('read 6 .0', FFake.Asked[5]);
  FFake.Answer(6, 'G=9');
  FTree.Poll;
  AssertEquals('P=2|>G=9!|', Shown);
end;

procedure TDebugValueTreeTests.AHiddenTreeAsksNothing;
begin
  FTree.IsShown := False;
  FTree.Stop('Work', 0);
  Next('');
  FTree.IsShown := True;
  Next('variables');
end;

procedure TDebugValueTreeTests.ARunningProgramIsAskedNothing;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'A={T}#7');
  FTree.Poll;
  FTree.Go;
  FTree.Open(Find('A'), True);
  Next('');
  AssertEquals('A={T}?|', Shown);
  FTree.Clear('It has ended.');
  AssertEquals('', Shown);
  AssertEquals('It has ended.', FTree.Note);
end;

procedure TDebugValueTreeTests.WatchesKeepTheirPlaces;
var
  Kept: Integer;
begin
  FTree.ShowExpressions(['A', 'B'], True);
  AssertEquals('A=?|B=?|=?|', Shown);
  AssertTrue('a free line at the end', FTree.Node(FTree.Roots[2]).IsNew);
  FTree.Stop('Work', 0);
  FTree.Poll;
  AssertEquals('evaluate A|evaluate B', string.Join('|',
    FFake.Asked.ToStringArray));
  FFake.Answer(2, 'B=2');
  FFake.Answer(1, 'A={T}#4');
  FTree.Poll;
  AssertEquals('A={T}|B=2|=?|', Shown);
  FTree.Open(Find('A'), True);
  Kept := Find('A');
  FTree.ShowExpressions(['C', 'A'], True);
  AssertEquals('the same one', Kept, Find('A'));
  AssertTrue(FTree.Node(Kept).IsOpen);
  FTree.Refresh(True);
  FFake.Asked.Clear;
  FTree.Poll;
  AssertEquals('evaluate C calls|evaluate A calls', string.Join('|',
    FFake.Asked.ToStringArray));
end;

procedure TDebugValueTreeTests.ARefusedWatchSaysWhy;
begin
  FTree.ShowExpressions(['A'], False);
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Refuse(1, 'nobody knows A');
  FTree.Poll;
  AssertEquals('A=nobody knows A|', Shown);
  AssertTrue(FTree.Node(Find('A')).Line.Failed);
  FTree.Stop('Other', 0);
  FTree.Poll;
  FFake.Answer(2, 'A=1');
  FTree.Poll;
  AssertFalse(FTree.Node(Find('A')).Line.Failed);
end;

procedure TDebugValueTreeTests.AWatchedCallWaitsToBeAskedForAgain;
begin
  FTree.Stop('Work', 0);
  FTree.ShowExpressions(['A()'], False);
  FTree.Poll;
  AssertEquals('it runs when it is typed', 'evaluate A() calls',
    FFake.Asked[0]);
  FFake.Answer(1, 'A()=5');
  FTree.Poll;
  AssertEquals('A()=5|', Shown);
  FTree.Stop('Work', 0);
  FTree.Poll;
  AssertEquals('not by itself at the next stop', 'evaluate A()',
    FFake.Asked[1]);
  FFake.Answer(2, 'A()=...');
  FTree.Poll;
  AssertEquals('the last value stays, marked as old', 'A()=5?|', Shown);
  FTree.ReadNow(Find('A()'));
  FTree.Poll;
  AssertEquals('a click runs it', 'evaluate A() calls', FFake.Asked[2]);
end;

procedure TDebugValueTreeTests.UnknownClassesAreToldAndThenAskedAgain;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'A={T}#7');
  FTree.Poll;
  FTree.Open(Find('A'), True);
  FTree.Poll;
  FFake.Answer(2, 'P=1', 'TShape');
  FTree.Poll;
  AssertEquals('TShape', FTree.TakeUnknown[0].Name);
  AssertEquals('once', 0, Length(FTree.TakeUnknown));
  AssertEquals(2, FFake.Asked.Count);
  FTree.NamesAreKnown;
  FTree.Poll;
  AssertEquals('open 7', FFake.Asked[2]);
  FFake.Answer(3, 'P=2');
  FTree.Poll;
  FTree.NamesAreKnown;
  FTree.Poll;
  AssertEquals('that is all', 3, FFake.Asked.Count);
end;

procedure TDebugValueTreeTests.AWatchWaitsForTheNamesItNeeds;
begin
  FTree.ShowExpressions(['A.Twice'], False);
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Refuse(1, 'Member not found: Twice', 'TShape');
  FTree.Poll;
  AssertEquals('TShape', FTree.TakeUnknown[0].Name);
  FTree.NamesAreKnown;
  FTree.Poll;
  AssertEquals('evaluate A.Twice', FFake.Asked[1]);
  FFake.Answer(2, 'A.Twice=42');
  FTree.Poll;
  AssertEquals('A.Twice=42|', Shown);
end;

procedure TDebugValueTreeTests.AViewedTypeIsAskedForEachTime;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'A={T}#7|B=1');
  FTree.Poll;
  FTree.ViewAs(Find('A'), 'TShape');
  FTree.Poll;
  FFake.Answer(2, 'A={T}#8|B=1');
  FTree.Poll;
  AssertEquals('evaluate A as TShape', FFake.Asked[2]);
  FFake.Answer(3, 'A={TShape}#9');
  FTree.Poll;
  AssertEquals('A={TShape}|B=1|', Shown);
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(4, 'A={T}#1|B=1');
  FTree.Poll;
  AssertEquals('evaluate A as TShape', FFake.Asked[4]);
  FTree.ViewAs(Find('A'), '');
  FTree.Poll;
  AssertEquals('variables', FFake.Asked[5]);
end;

procedure TDebugValueTreeTests.AFrameWithoutValuesSaysWhy;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Refuse(1, 'frame 0 has no debug information.');
  FTree.Poll;
  AssertEquals('frame 0 has no debug information.', FTree.Note);
  AssertEquals('', Shown);
end;

procedure TDebugValueTreeTests.ARefusedReadIsNotRepeated;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'P=1#5');
  FTree.Poll;
  FTree.Open(Find('P'), True);
  FTree.Poll;
  FFake.Answer(2, 'G=...');
  FTree.Poll;
  SeeAll;
  FTree.Poll;
  FFake.Refuse(3, 'it broke');
  FTree.Poll;
  AssertEquals('P=1|>G=it broke|', Shown);
  FTree.Poll;
  AssertEquals('it is asked once', 3, FFake.Asked.Count);
  AssertFalse(FTree.IsWaiting);
end;

procedure TDebugValueTreeTests.AnotherFrameMarksNothingAsChanged;
begin
  FTree.ShowExpressions(['A'], False);
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'A=1');
  FTree.Poll;
  FTree.Stop('Caller', 1);
  FTree.Poll;
  FFake.Answer(2, 'A=2');
  FTree.Poll;
  AssertEquals('another variable, not another value', 'A=2|', Shown);
end;

procedure TDebugValueTreeTests.AnotherThreadMarksNothingAsChanged;
begin
  FTree.ShowExpressions(['A'], False);
  FTree.Stop('Work', 0, 7);
  FTree.Poll;
  FFake.Answer(1, 'A=1');
  FTree.Poll;
  FTree.Stop('Work', 0, 8);
  FTree.Poll;
  FFake.Answer(2, 'A=2');
  FTree.Poll;
  AssertEquals('another variable, not another value', 'A=2|', Shown);
  FTree.Stop('Work', 0, 8);
  FTree.Poll;
  FFake.Answer(3, 'A=3');
  FTree.Poll;
  AssertEquals('the same variable has changed', 'A=3!|', Shown);
end;

procedure TDebugValueTreeTests.WhatWasForgottenIsKnownByItsGeneration;
var
  Generation, Kept: Integer;
begin
  FTree.Stop('Work', 0);
  FTree.Poll;
  FFake.Answer(1, 'A=1|B=2');
  FTree.Poll;
  Kept := Find('B');
  Generation := FTree.Generation;
  FTree.Stop('Work', 0);
  AssertEquals('a step keeps the nodes', Generation, FTree.Generation);
  FTree.Stop('Other', 0);
  AssertTrue('another routine does not', Generation <> FTree.Generation);
  AssertEquals('and an old node is empty', '', FTree.Node(Kept).Line.Name);
end;

initialization
  RegisterTest(TDebugValueTreeTests);

end.
