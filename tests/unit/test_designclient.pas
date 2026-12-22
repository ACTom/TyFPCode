unit test_designclient;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_controller,
  tyfpcode.core.process, tyfpcode.design.client, tyfpcode.design.protocol;

type
  TDesignerClientTests = class(TTestCase)
  private
    FAnswers: TStringList;
    FClient: TTyDesignerClient;
    FLost: Integer;
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FRequests: Integer;
    function Ask(AVerb: TTyDesignerVerb;
      const AComponents: string = ''): Int64;
    function Arguments: string;
    function Written(AIndex: Integer): TTyDesignerRequest;
    procedure HandleAnswer(Sender: TObject;
      const ARequest: TTyDesignerRequest;
      const AResponse: TTyDesignerResponse);
    procedure HandleLost(Sender: TObject);
    procedure HandleRequest(Sender: TObject);
    procedure Reply(ACorrelation: Int64; AVerb: TTyDesignerVerb;
      AGeneration: Int64; ADesign: Int64 = 0);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheFirstRequestStartsTheHost;
    procedure AWarmedHostRunsBeforeAnythingIsAsked;
    procedure RequestsCarryTheSessionAndTheVersions;
    procedure AnAnswerBringsItsRequestAlong;
    procedure AnAnswerInPiecesIsPutTogether;
    procedure ManyAnswersInOnePieceAllArrive;
    procedure AnAnswerNobodyAskedForIsDropped;
    procedure ANoticeNeedsNoRequest;
    procedure AnAnswerOfAHostThatIsGoneIsDropped;
    procedure ADeadHostIsReportedOnceAndNotStartedAgain;
    procedure AHostThatCannotStartSaysWhy;
    procedure StoppingIsNoLoss;
    procedure TheLazarusFolderAndSafeModeReachTheHost;
    procedure EveryRequestAnnouncesItself;
  end;

implementation

const
  FakeHostPath = 'C:\fake\tyfpcode-designerhost.exe';

procedure TDesignerClientTests.SetUp;
begin
  inherited SetUp;
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;
  FAnswers := TStringList.Create;
  FLost := 0;
  FRequests := 0;
  FClient := TTyDesignerClient.Create(FProcessesRef, FakeHostPath,
    'session-1');
  FClient.OnAnswer := @HandleAnswer;
  FClient.OnLost := @HandleLost;
  FClient.OnRequest := @HandleRequest;
end;

procedure TDesignerClientTests.TearDown;
begin
  FreeAndNil(FClient);
  FAnswers.Free;
  FProcessesRef := nil;
  FProcesses := nil;
  inherited TearDown;
end;

procedure TDesignerClientTests.HandleAnswer(Sender: TObject;
  const ARequest: TTyDesignerRequest; const AResponse: TTyDesignerResponse);
begin
  FAnswers.Add(DesignerVerbName(AResponse.Verb) + ':' +
    ARequest.Components);
end;

procedure TDesignerClientTests.HandleLost(Sender: TObject);
begin
  Inc(FLost);
end;

procedure TDesignerClientTests.HandleRequest(Sender: TObject);
begin
  Inc(FRequests);
end;

function TDesignerClientTests.Ask(AVerb: TTyDesignerVerb;
  const AComponents: string): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := AVerb;
  Request.Components := AComponents;
  Result := FClient.Send(Request);
end;

function TDesignerClientTests.Arguments: string;
var
  Argument: string;
begin
  Result := '';
  for Argument in FProcesses.LastRunner.Spec.Arguments do
    Result := Result + Argument + ' ';
end;

function TDesignerClientTests.Written(AIndex: Integer): TTyDesignerRequest;
var
  Reason: string;
begin
  AssertTrue('the host got a request', DecodeDesignerRequest(
    FProcesses.LastRunner.Written[AIndex], Result, Reason));
end;

procedure TDesignerClientTests.Reply(ACorrelation: Int64;
  AVerb: TTyDesignerVerb; AGeneration, ADesign: Int64);
var
  Response: TTyDesignerResponse;
begin
  Response := Default(TTyDesignerResponse);
  Response.Outcome := dvoOk;
  Response.Verb := AVerb;
  Response.Correlation := ACorrelation;
  Response.SessionGeneration := AGeneration;
  Response.DesignRevision := ADesign;
  FProcesses.LastRunner.QueueChunk(Response.Encode + #10);
end;

procedure TDesignerClientTests.TheFirstRequestStartsTheHost;
begin
  AssertEquals('nothing runs before', 0, FProcesses.CreatedCount);
  Ask(dsvOpen);
  AssertEquals('one host', 1, FProcesses.CreatedCount);
  AssertEquals('from its own program', FakeHostPath,
    FProcesses.LastRunner.Spec.Executable);
  AssertEquals('with the request', 1, FProcesses.LastRunner.Written.Count);
  Ask(dsvFrame);
  AssertEquals('the next request uses it', 1, FProcesses.CreatedCount);
end;

procedure TDesignerClientTests.AWarmedHostRunsBeforeAnythingIsAsked;
begin
  FClient.WarmHost;
  AssertTrue('it runs', FClient.IsRunning);
  AssertEquals('and was asked nothing', 0,
    FProcesses.LastRunner.Written.Count);
end;

procedure TDesignerClientTests.RequestsCarryTheSessionAndTheVersions;
var
  First, Second: Int64;
begin
  FClient.LfmVersion := 7;
  First := Ask(dsvOpen);
  Reply(First, dsvOpen, 1, 4);
  FClient.Poll;
  Second := Ask(dsvInspect, 'Button1');
  AssertTrue('each has a number of its own', First <> Second);
  AssertEquals('the session', 'session-1', Written(1).SessionId);
  AssertEquals('its generation', Int64(1), Written(1).SessionGeneration);
  AssertEquals('the document version', Int64(7),
    Written(1).LfmDocumentVersion);
  AssertEquals('the design the host reported', Int64(4),
    Written(1).DesignRevision);
end;

procedure TDesignerClientTests.AnAnswerBringsItsRequestAlong;
var
  First, Second: Int64;
begin
  First := Ask(dsvInspect, 'Button1');
  Second := Ask(dsvInspect, 'Edit1');
  AssertEquals('two are open', 2, FClient.PendingCount);
  Reply(Second, dsvInspect, 1);
  FClient.Poll;
  AssertEquals('the second is known again', 'inspect:Edit1',
    FAnswers.CommaText);
  Reply(First, dsvInspect, 1);
  FClient.Poll;
  AssertEquals('and so is the first', 'inspect:Edit1,inspect:Button1',
    FAnswers.CommaText);
  AssertEquals('none is open', 0, FClient.PendingCount);
end;

procedure TDesignerClientTests.AnAnswerInPiecesIsPutTogether;
var
  Line: string;
  Number: Int64;
  Response: TTyDesignerResponse;
begin
  Number := Ask(dsvFrame);
  Response := Default(TTyDesignerResponse);
  Response.Outcome := dvoOk;
  Response.Verb := dsvFrame;
  Response.Correlation := Number;
  Response.SessionGeneration := 1;
  Line := Response.Encode + #10;
  FProcesses.LastRunner.QueueChunk(Copy(Line, 1, 20));
  FClient.Poll;
  AssertEquals('half a line is no answer', 0, FAnswers.Count);
  FProcesses.LastRunner.QueueChunk(Copy(Line, 21, MaxInt));
  FClient.Poll;
  AssertEquals('the rest makes it one', 1, FAnswers.Count);
end;

procedure TDesignerClientTests.ManyAnswersInOnePieceAllArrive;
var
  Index: Integer;
  Numbers: array[0..2] of Int64;
begin
  for Index := 0 to 2 do
    Numbers[Index] := Ask(dsvInspect, IntToStr(Index));
  for Index := 0 to 2 do
    Reply(Numbers[Index], dsvInspect, 1);
  FClient.Poll;
  AssertEquals('in their order', 'inspect:0,inspect:1,inspect:2',
    FAnswers.CommaText);
end;

procedure TDesignerClientTests.AnAnswerNobodyAskedForIsDropped;
begin
  Ask(dsvOpen);
  Reply(99, dsvOpen, 1);
  FClient.Poll;
  AssertEquals('it goes nowhere', 0, FAnswers.Count);
  AssertEquals('and the open one stays open', 1, FClient.PendingCount);
end;

procedure TDesignerClientTests.ANoticeNeedsNoRequest;
begin
  Ask(dsvOpen);
  Reply(0, dsvNotice, 1);
  FClient.Poll;
  AssertEquals('a change of the host''s own arrives', 'notice:',
    FAnswers.CommaText);
end;

procedure TDesignerClientTests.AnAnswerOfAHostThatIsGoneIsDropped;
var
  Number: Int64;
begin
  Ask(dsvOpen);
  FClient.Stop;
  Number := Ask(dsvOpen);
  AssertEquals('the next host has the next generation', Int64(2),
    FClient.SessionGeneration);
  Reply(Number, dsvOpen, 1);
  FClient.Poll;
  AssertEquals('an answer of the first is not taken', 0, FAnswers.Count);
end;

procedure TDesignerClientTests.ADeadHostIsReportedOnceAndNotStartedAgain;
begin
  Ask(dsvOpen);
  FProcesses.LastRunner.QueueExit(217);
  FClient.Poll;
  FClient.Poll;
  AssertEquals('one report', 1, FLost);
  AssertEquals('with its exit code', 217, FClient.ExitCode);
  AssertEquals('what was open is gone', 0, FClient.PendingCount);
  AssertEquals('whether to start again is not decided here', 1,
    FProcesses.CreatedCount);
  Ask(dsvOpen);
  AssertEquals('the next request starts one', 2, FProcesses.CreatedCount);
end;

procedure TDesignerClientTests.AHostThatCannotStartSaysWhy;
begin
  FProcesses.FailEveryStart('the file is missing');
  Ask(dsvOpen);
  FClient.Poll;
  AssertEquals('it counts as lost', 1, FLost);
  AssertEquals('with the reason', 'the file is missing', FClient.Failure);
end;

procedure TDesignerClientTests.StoppingIsNoLoss;
begin
  Ask(dsvOpen);
  FClient.Stop;
  FClient.Poll;
  AssertEquals('nobody is told', 0, FLost);
  AssertFalse('and nothing runs', FClient.IsRunning);
end;

procedure TDesignerClientTests.TheLazarusFolderAndSafeModeReachTheHost;
begin
  FClient.LazarusFolder := 'C:\lazarus\';
  FClient.SafeMode := True;
  Ask(dsvOpen);
  AssertTrue('the folder: ' + Arguments,
    Pos('--lazarus=C:\lazarus\', Arguments) > 0);
  AssertTrue('and the mode', Pos('--safe', Arguments) > 0);
  AssertTrue('and the session', Pos('--session=session-1', Arguments) > 0);
end;

procedure TDesignerClientTests.EveryRequestAnnouncesItself;
begin
  Ask(dsvOpen);
  Ask(dsvFrame);
  AssertEquals('the window can wait for the answers', 2, FRequests);
end;

initialization
  RegisterTest(TDesignerClientTests);
end.
