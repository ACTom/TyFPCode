unit test_designclient;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_controller,
  tyfpcode.core.process, tyfpcode.design.client,
  tyfpcode.design.protocol;

type
  TDesignerClientTests = class(TTestCase)
  private
    FClient: TTyDesignerClient;
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FReceived: TStringList;
    FReceivedVerbs: TStringList;
    FRequests: Integer;
    function LastWritten: string;
    function SpecCarries(const AFragment: string): Boolean;
    function WrittenCount: Integer;
    procedure HandleRequest(Sender: TObject);
    procedure HandleResponse(Sender: TObject; AVerb: TTyDesignerVerb;
      const AResponse: TTyDesignerResponse);
    procedure Reply(ACorrelation: Int64; AOutcome: TTyDesignerOutcome);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure DeathRestartsTheHostWithAGenerationBump;
    procedure SupersededResponsesNeverReachTheCaller;
    procedure ProfileSwitchKeepsTheSessionId;
    procedure StalePrepareIsRefusedBeforeSend;
    procedure FirstRequestReachesTheHost;
    procedure AWarmedHostRunsBeforeAnythingIsAsked;
    procedure AWarmedHostThatDiesWaitsForTheFirstRequest;
    procedure EveryRequestAnnouncesItself;
    procedure CorrelationsAreFreshForEveryRequest;
    procedure UnknownCorrelationIsDiscardedNotCounted;
    procedure RollbackRestoresThePreviousProfile;
    procedure CreateCarriesClassAndParent;
    procedure ResizeCarriesSize;
    procedure StaleDeleteRefusesBeforeSend;
    procedure InspectorAnswerReachesTheCaller;
    procedure SupersededGestureUpdateDrops;
    procedure RenameCarriesTheNewName;
    procedure EventsAnswerReachesTheCaller;
    procedure StaleAssignRefusesBeforeSend;
    procedure SupersededEventsAnswerDrops;
    procedure ActivationCarriesTheNewKey;
    procedure UnhealthyGenerationRefusesBeforeSend;
    procedure SessionIdSurvivesActivation;
  end;

implementation

const
  FakeHostPath = 'C:\fake\tyfpcode-designerhost.exe';
  BaseProfileKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';
  ButtonProfileKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4,atflatcontrols@a11815006f884f20625ba3aacedf18ef1f72ecf7|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';
  SampleLfmPath = 'D:\work\demo\unit1.lfm';

procedure TDesignerClientTests.SetUp;
begin
  inherited SetUp;
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;
  FReceived := TStringList.Create;
  FReceivedVerbs := TStringList.Create;
  FClient := TTyDesignerClient.Create(FProcessesRef, FakeHostPath,
    'session-1', BaseProfileKey);
  FClient.OnResponse := @HandleResponse;
end;

procedure TDesignerClientTests.TearDown;
begin
  FClient.Free;
  FClient := nil;
  FReceivedVerbs.Free;
  FReceived.Free;
  FProcessesRef := nil;
  FProcesses := nil;
  inherited TearDown;
end;

procedure TDesignerClientTests.HandleResponse(Sender: TObject;
  AVerb: TTyDesignerVerb; const AResponse: TTyDesignerResponse);
begin
  FReceived.Add(IntToStr(AResponse.Correlation));
  FReceivedVerbs.Add(DesignerVerbName(AVerb));
end;

function TDesignerClientTests.WrittenCount: Integer;
begin
  Result := 0;
  if Assigned(FProcesses.LastRunner) then
    Result := FProcesses.LastRunner.Written.Count;
end;

function TDesignerClientTests.LastWritten: string;
begin
  Result := '';
  if WrittenCount > 0 then
    Result := FProcesses.LastRunner.Written[WrittenCount - 1];
end;

function TDesignerClientTests.SpecCarries(const AFragment: string): Boolean;
var
  Index: Integer;
begin
  Result := False;
  if not Assigned(FProcesses.LastRunner) then
    Exit;
  for Index := 0 to High(FProcesses.LastRunner.Spec.Arguments) do
    if Pos(AFragment, FProcesses.LastRunner.Spec.Arguments[Index]) > 0 then
      Exit(True);
end;

procedure TDesignerClientTests.Reply(ACorrelation: Int64;
  AOutcome: TTyDesignerOutcome);
var
  Response: TTyDesignerResponse;
begin
  Response := Default(TTyDesignerResponse);
  Response.Outcome := AOutcome;
  Response.Correlation := ACorrelation;
  Response.SessionId := FClient.SessionId;
  Response.SessionGeneration := FClient.SessionGeneration;
  Response.LfmDocumentVersion := FClient.LfmDocumentVersion;
  Response.DesignRevision := FClient.DesignRevision;
  Response.FrameGeneration := FClient.FrameGeneration;
  FProcesses.LastRunner.QueueChunk(UTF8String(Response.Encode + #10));
  FClient.Poll;
end;

procedure TDesignerClientTests.DeathRestartsTheHostWithAGenerationBump;
var
  SessionBefore: string;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  AssertEquals('no restart yet', 0, FClient.Restarts);
  AssertEquals('the first generation is one', Int64(1),
    FClient.SessionGeneration);
  SessionBefore := FClient.SessionId;

  FProcesses.LastRunner.QueueExit(1);
  FClient.Poll;

  AssertEquals('death restarts the host', 1, FClient.Restarts);
  AssertEquals('the generation bumps', Int64(2),
    FClient.SessionGeneration);
  AssertEquals('the session survives the restart', SessionBefore,
    FClient.SessionId);
  AssertEquals('the restart starts a second host', 2,
    FProcesses.CreatedCount);
  AssertTrue('and the client runs again', FClient.IsRunning);
end;

procedure TDesignerClientTests.SupersededResponsesNeverReachTheCaller;
var
  FrameId: Int64;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  FrameId := FClient.RequestFrame;
  AssertTrue('the frame request is issued', FrameId > 0);
  FClient.NoteLfmChanged(8);
  Reply(FrameId, dvoOk);
  AssertEquals('a result for the old lfm never reaches the caller', 0,
    FReceived.Count);
  AssertEquals('and it is counted as dropped', 1, FClient.DroppedStale);
end;

procedure TDesignerClientTests.ProfileSwitchKeepsTheSessionId;
var
  SessionBefore: string;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  SessionBefore := FClient.SessionId;
  AssertTrue('the second profile builds', FClient.BuildProfile(
    ButtonProfileKey, 'C:\fake\designerhost-button.exe'));
  AssertTrue('the switch succeeds', FClient.SwitchProfile(
    ButtonProfileKey));
  AssertEquals('the session survives the switch', SessionBefore,
    FClient.SessionId);
  AssertEquals('the active profile is the new one', ButtonProfileKey,
    FClient.ActiveProfileKey);
  AssertEquals('the previous profile is kept', BaseProfileKey,
    FClient.PreviousProfileKey);
  AssertEquals('the switch restarts the host', 2, FProcesses.CreatedCount);
  AssertTrue('the new host carries the new profile',
    SpecCarries('atflatcontrols'));
end;

procedure TDesignerClientTests.StalePrepareIsRefusedBeforeSend;
var
  FreshId, StaleId: Int64;
  WrittenBefore: Integer;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  FClient.NoteLfmChanged(8);
  WrittenBefore := WrittenCount;
  StaleId := FClient.PrepareLfm('object M19Form: TTyForm' + #13#10 +
    'end' + #13#10, 7);
  AssertEquals('a stale prepare issues nothing', 0, StaleId);
  AssertEquals('and no line reaches the host', WrittenBefore,
    WrittenCount);
  AssertTrue('the refusal says stale', Pos('stale', FClient.LastRefusal)
    > 0);
  AssertTrue('the refusal names LfmDocumentVersion',
    Pos('LfmDocumentVersion', FClient.LastRefusal) > 0);
  FreshId := FClient.PrepareLfm('object M19Form: TTyForm' + #13#10 +
    'end' + #13#10, 8);
  AssertTrue('a fresh prepare is issued', FreshId > 0);
  AssertEquals('and exactly one line reaches the host', WrittenBefore + 1,
    WrittenCount);
end;

procedure TDesignerClientTests.FirstRequestReachesTheHost;
var
  Correlation: Int64;
begin
  Correlation := FClient.OpenForm(SampleLfmPath, 7);
  AssertTrue('the open is issued', Correlation > 0);
  AssertEquals('and exactly one line reaches the host', 1, WrittenCount);
  AssertTrue('and it is the open', Pos('"kind" : "open"', LastWritten)
    > 0);
end;

procedure TDesignerClientTests.HandleRequest(Sender: TObject);
begin
  Inc(FRequests);
end;

procedure TDesignerClientTests.AWarmedHostRunsBeforeAnythingIsAsked;
begin
  AssertFalse('no host runs before it is wanted', FClient.IsRunning);
  FClient.WarmHost;
  AssertTrue('warming starts the host', FClient.IsRunning);
  AssertEquals('without asking it anything', 0, WrittenCount);
  FClient.WarmHost;
  FClient.OpenForm(SampleLfmPath, 7);
  AssertEquals('the first request goes to the host that already runs', 1,
    FProcesses.CreatedCount);
  AssertEquals('as its first line', 1, WrittenCount);
end;

procedure TDesignerClientTests.AWarmedHostThatDiesWaitsForTheFirstRequest;
begin
  FClient.WarmHost;
  FProcesses.LastRunner.QueueExit(1);
  FClient.Poll;
  FClient.Poll;
  AssertEquals('no host is started again while nothing is asked', 1,
    FProcesses.CreatedCount);
  AssertFalse('so none runs', FClient.IsRunning);
  FClient.OpenForm(SampleLfmPath, 7);
  AssertEquals('the first request starts one', 2, FProcesses.CreatedCount);
  AssertEquals('and reaches it', 1, WrittenCount);
  FProcesses.LastRunner.QueueExit(1);
  FClient.Poll;
  AssertEquals('a host that dies at work is started again', 3,
    FProcesses.CreatedCount);
end;

procedure TDesignerClientTests.EveryRequestAnnouncesItself;
begin
  FClient.OnRequest := @HandleRequest;
  FClient.WarmHost;
  AssertEquals('warming asks nothing', 0, FRequests);
  FClient.OpenForm(SampleLfmPath, 7);
  FClient.RequestFrame;
  AssertEquals('each request is announced', 2, FRequests);
end;

procedure TDesignerClientTests.CorrelationsAreFreshForEveryRequest;
var
  First, Second: Int64;
begin
  First := FClient.OpenForm(SampleLfmPath, 7);
  Second := FClient.RequestFrame;
  AssertTrue('both requests are issued', (First > 0) and (Second > 0));
  AssertTrue('and their ids differ', First <> Second);
end;

procedure TDesignerClientTests.UnknownCorrelationIsDiscardedNotCounted;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  Reply(987654, dvoOk);
  AssertEquals('an unrecognised id is discarded', 0, FReceived.Count);
  AssertEquals('and is not counted as stale', 0, FClient.DroppedStale);
end;

procedure TDesignerClientTests.RollbackRestoresThePreviousProfile;
var
  SessionBefore: string;
begin
  AssertFalse('rollback with no previous profile fails',
    FClient.RollbackProfile);
  FClient.OpenForm(SampleLfmPath, 7);
  SessionBefore := FClient.SessionId;
  AssertTrue('the second profile builds', FClient.BuildProfile(
    ButtonProfileKey, 'C:\fake\designerhost-button.exe'));
  AssertTrue('the switch succeeds', FClient.SwitchProfile(
    ButtonProfileKey));
  AssertTrue('the rollback succeeds', FClient.RollbackProfile);
  AssertEquals('the active profile is the base one again',
    BaseProfileKey, FClient.ActiveProfileKey);
  AssertEquals('the session survives the rollback', SessionBefore,
    FClient.SessionId);
  AssertEquals('switch plus rollback restart twice', 3,
    FProcesses.CreatedCount);
end;

procedure TDesignerClientTests.CreateCarriesClassAndParent;
var
  CreateId: Int64;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  CreateId := FClient.CreateComponent('M19Button2', 'TATButton',
    'M19Form', 7);
  AssertTrue('the create is issued', CreateId > 0);
  AssertTrue('and it is the create', Pos('"kind" : "create"', LastWritten) > 0);
  AssertTrue('and it names the component', Pos('M19Button2', LastWritten) > 0);
  AssertTrue('and it names the class', Pos('TATButton', LastWritten) > 0);
  AssertTrue('and it names the parent', Pos('M19Form', LastWritten) > 0);
end;

procedure TDesignerClientTests.ResizeCarriesSize;
var
  ResizeId: Int64;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  ResizeId := FClient.ResizeComponent('M19Button', 200, 60, 7);
  AssertTrue('the resize is issued', ResizeId > 0);
  AssertTrue('and it is the resize', Pos('"kind" : "resize"', LastWritten) > 0);
  AssertTrue('and it names the component', Pos('M19Button', LastWritten) > 0);
end;

procedure TDesignerClientTests.StaleDeleteRefusesBeforeSend;
var
  StaleId: Int64;
  WrittenBefore: Integer;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  FClient.NoteLfmChanged(8);
  WrittenBefore := WrittenCount;
  StaleId := FClient.DeleteComponent('M19Button', 7);
  AssertEquals('a stale delete issues nothing', 0, StaleId);
  AssertEquals('and no line reaches the host', WrittenBefore, WrittenCount);
  AssertTrue('the refusal names LfmDocumentVersion',
    Pos('LfmDocumentVersion', FClient.LastRefusal) > 0);
end;

procedure TDesignerClientTests.InspectorAnswerReachesTheCaller;
var
  InspectorId: Int64;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  InspectorId := FClient.RequestInspector('M19Button');
  AssertTrue('the inspector read is issued', InspectorId > 0);
  Reply(InspectorId, dvoOk);
  AssertEquals('the answer reaches the caller', 1, FReceived.Count);
  AssertEquals('and it is the inspector', 'inspector', FReceivedVerbs[0]);
end;

procedure TDesignerClientTests.SupersededGestureUpdateDrops;
var
  GestureId: Int64;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  GestureId := FClient.BeginGesture('gesture-1', 'move', 7);
  AssertTrue('the gesture begin is issued', GestureId > 0);
  FClient.NoteLfmChanged(8);
  Reply(GestureId, dvoOk);
  AssertEquals('a result for the old lfm never reaches the caller', 0,
    FReceived.Count);
  AssertEquals('and it is counted as dropped', 1, FClient.DroppedStale);
end;

procedure TDesignerClientTests.RenameCarriesTheNewName;
var
  RenameId: Int64;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  RenameId := FClient.RenameComponent('M19Button', 'M19Accept', 7);
  AssertTrue('the rename is issued', RenameId > 0);
  AssertTrue('and it is the rename', Pos('"kind" : "rename"', LastWritten) > 0);
  AssertTrue('and it names the component', Pos('M19Button', LastWritten) > 0);
  AssertTrue('and it names the new name', Pos('M19Accept', LastWritten) > 0);
end;

procedure TDesignerClientTests.EventsAnswerReachesTheCaller;
var
  EventsId: Int64;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  EventsId := FClient.RequestEvents('M19Button', 7);
  AssertTrue('the events read is issued', EventsId > 0);
  Reply(EventsId, dvoOk);
  AssertEquals('the answer reaches the caller', 1, FReceived.Count);
  AssertEquals('and it is the events', 'events', FReceivedVerbs[0]);
end;

procedure TDesignerClientTests.StaleAssignRefusesBeforeSend;
var
  StaleId: Int64;
  WrittenBefore: Integer;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  FClient.NoteLfmChanged(8);
  WrittenBefore := WrittenCount;
  StaleId := FClient.AssignEvent('M19Button', 'OnClick', 'M19ButtonClick', 7);
  AssertEquals('a stale assign issues nothing', 0, StaleId);
  AssertEquals('and no line reaches the host', WrittenBefore, WrittenCount);
  AssertTrue('the refusal names LfmDocumentVersion',
    Pos('LfmDocumentVersion', FClient.LastRefusal) > 0);
end;

procedure TDesignerClientTests.SupersededEventsAnswerDrops;
var
  EventsId: Int64;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  EventsId := FClient.RequestEvents('M19Button', 7);
  AssertTrue('the events read is issued', EventsId > 0);
  FClient.NoteLfmChanged(8);
  Reply(EventsId, dvoOk);
  AssertEquals('a result for the old lfm never reaches the caller', 0,
    FReceived.Count);
  AssertEquals('and it is counted as dropped', 1, FClient.DroppedStale);
end;

procedure TDesignerClientTests.ActivationCarriesTheNewKey;
var
  Reason: string;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  AssertTrue('the healthy generation activates',
    FClient.ActivateGeneration(ButtonProfileKey, BaseProfileKey, True,
      Reason));
  AssertEquals('the active profile is the new one', ButtonProfileKey,
    FClient.ActiveProfileKey);
  AssertTrue('the new host carries the new profile',
    SpecCarries('atflatcontrols'));
  FClient.OpenForm(SampleLfmPath, 7);
  AssertTrue('the open carries the new key',
    Pos(ButtonProfileKey, LastWritten) > 0);
end;

procedure TDesignerClientTests.UnhealthyGenerationRefusesBeforeSend;
var
  Reason: string;
  CreatedBefore: Integer;
  WrittenBefore: Integer;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  CreatedBefore := FProcesses.CreatedCount;
  WrittenBefore := WrittenCount;
  AssertFalse('an unhealthy generation refuses',
    FClient.ActivateGeneration(ButtonProfileKey, BaseProfileKey, False,
      Reason));
  AssertTrue('the refusal names health', Pos('healthy', Reason) > 0);
  AssertEquals('the active profile stays put', BaseProfileKey,
    FClient.ActiveProfileKey);
  AssertEquals('no host restarts on a refused activation', CreatedBefore,
    FProcesses.CreatedCount);
  AssertEquals('and no line reaches the host', WrittenBefore,
    WrittenCount);
end;

procedure TDesignerClientTests.SessionIdSurvivesActivation;
var
  Reason: string;
  SessionBefore: string;
begin
  FClient.OpenForm(SampleLfmPath, 7);
  SessionBefore := FClient.SessionId;
  AssertTrue('the healthy generation activates',
    FClient.ActivateGeneration(ButtonProfileKey, BaseProfileKey, True,
      Reason));
  AssertEquals('the session survives the activation', SessionBefore,
    FClient.SessionId);
  AssertFalse('a stale base refuses',
    FClient.ActivateGeneration(BaseProfileKey, BaseProfileKey, True,
      Reason));
  AssertTrue('the stale refusal names the base',
    Pos('stale', Reason) > 0);
end;

initialization
  RegisterTest(TDesignerClientTests);

end.
