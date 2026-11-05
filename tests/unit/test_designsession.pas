unit test_designsession;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.session,
  tyfpcode.design.protocol;

type
  TDesignerSessionTests = class(TTestCase)
  private
    function NewLoadedSession(const ASessionId: string): TTyDesignerSession;
  published
    procedure NewSessionStartsClosedWithIdentity;
    procedure LifecycleWalksFromClosedThroughEveryState;
    procedure GenerationBumpKeepsSessionIdAndRetiresOldHandles;
    procedure StalePrepareRefusesByNameWhileFreshStages;
    procedure FrameMismatchRefusesWhileFreshAdvances;
    procedure InvalidLfmKeepsLastValidPreview;
    procedure OfferedStaleRequestRefusesThroughProtocol;
    procedure SessionStatesCarryDistinctNames;
    procedure MissingKeepsPreviewPlusNamesTheClass;
    procedure ResolveReentersLoading;
    procedure ReopenReentersLoadingOnTheNewGeneration;
    procedure TransientGestureCancelsByNameWhileCommittedStays;
  end;

implementation

const
  ValidLfmOne = 'object M19Form: TTyForm' + #13#10 +
    '  Width = 480' + #13#10 + 'end' + #13#10;
  ValidLfmTwo = 'object M19Form: TTyForm' + #13#10 +
    '  Width = 640' + #13#10 + 'end' + #13#10;
  ButtonProfileKeyForSession = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4,atflatcontrols@a11815006f884f20625ba3aacedf18ef1f72ecf7|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';

function TDesignerSessionTests.NewLoadedSession(
  const ASessionId: string): TTyDesignerSession;
begin
  Result := TTyDesignerSession.Create(ASessionId);
  Result.Provision;
  Result.BeginLoad(5);
  Result.FinishLoad(1, 1, 'frame-1');
end;

procedure TDesignerSessionTests.NewSessionStartsClosedWithIdentity;
var
  Session: TTyDesignerSession;
begin
  Session := TTyDesignerSession.Create('session-7');
  try
    AssertTrue('a new session starts closed', Session.State = dssClosed);
    AssertEquals('a new session keeps its identity', 'session-7',
      Session.SessionId);
    AssertEquals('a new session starts on its first generation', Int64(1),
      Session.Generation);
    AssertFalse('a new session holds no preview', Session.PreviewValid);
    AssertFalse('a new session holds no staged prepare',
      Session.HasPrepared);
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.LifecycleWalksFromClosedThroughEveryState;
var
  Session: TTyDesignerSession;
begin
  Session := TTyDesignerSession.Create('session-walk');
  try
    AssertTrue('the walk starts closed', Session.State = dssClosed);
    Session.Provision;
    AssertTrue('provisioning follows closed',
      Session.State = dssProvisioning);
    Session.BeginLoad(5);
    AssertTrue('loading follows provisioning', Session.State = dssLoading);
    Session.FinishLoad(1, 1, 'frame-1');
    AssertTrue('ready follows loading', Session.State = dssReady);
    Session.BeginGesture;
    AssertTrue('a gesture leaves ready', Session.State = dssGesture);
    Session.EndGesture(2, 2);
    AssertTrue('a finished gesture returns to ready',
      Session.State = dssReady);
    AssertEquals('the gesture advances the design revision', Int64(2),
      Session.DesignRevision);
    Session.BeginResynchronize;
    AssertTrue('resynchronizing leaves ready',
      Session.State = dssResynchronizing);
    Session.FinishResynchronize(3, 3, 'frame-3');
    AssertTrue('ready follows resynchronizing',
      Session.State = dssReady);
    Session.Degrade('the host runs slowly');
    AssertTrue('degraded follows ready', Session.State = dssDegraded);
    AssertTrue('the degrade reason is kept',
      Pos('slowly', Session.LastReason) > 0);
    Session.NotifyDisconnected;
    AssertTrue('disconnected follows degraded',
      Session.State = dssDisconnected);
    Session.Restart;
    AssertTrue('restarting follows disconnected',
      Session.State = dssRestarting);
    Session.FinishRestart;
    AssertTrue('provisioning follows restarting',
      Session.State = dssProvisioning);
    Session.Fail('the host never came back');
    AssertTrue('failed follows provisioning', Session.State = dssFailed);
    Session.Close;
    AssertTrue('the walk ends closed', Session.State = dssClosed);
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.GenerationBumpKeepsSessionIdAndRetiresOldHandles;
var
  NewDesign, NewGeneration, OldDesign, OldGeneration: Int64;
  Session: TTyDesignerSession;
begin
  Session := NewLoadedSession('session-7');
  try
    OldGeneration := Session.Generation;
    OldDesign := Session.DesignRevision;
    Session.Restart;
    NewGeneration := Session.Generation;
    NewDesign := Session.DesignRevision;
    AssertEquals('the session id survives the restart', 'session-7',
      Session.SessionId);
    AssertEquals('the restart bumps the generation by one',
      OldGeneration + 1, NewGeneration);
    AssertFalse('the old generation handle is retired',
      Session.GenerationIsCurrent(OldGeneration));
    AssertTrue('the new generation handle is current',
      Session.GenerationIsCurrent(NewGeneration));
    AssertFalse('an old generation handle never validates',
      Session.HandleIsCurrent(OldGeneration, OldDesign));
    AssertTrue('the new handle validates against the design revision',
      Session.HandleIsCurrent(NewGeneration, NewDesign));
    AssertFalse('a mismatched design revision never validates',
      Session.HandleIsCurrent(NewGeneration, OldDesign - 1));
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.StalePrepareRefusesByNameWhileFreshStages;
var
  Reason: string;
  Session: TTyDesignerSession;
begin
  Session := NewLoadedSession('session-7');
  try
    AssertFalse('a prepare based on an older lfm version refuses',
      Session.TryPrepare(4, 'payload-stale', Reason));
    AssertTrue('the refusal says stale', Pos('stale', Reason) > 0);
    AssertTrue('the refusal names LfmDocumentVersion',
      Pos('LfmDocumentVersion', Reason) > 0);
    AssertFalse('a refused prepare stages nothing', Session.HasPrepared);
    AssertTrue('a prepare based on the current version stages',
      Session.TryPrepare(5, 'payload-fresh', Reason));
    AssertTrue('a staged prepare carries a reason', Session.HasPrepared);
    AssertEquals('the staged payload is kept', 'payload-fresh',
      Session.PreparedPayload);
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.FrameMismatchRefusesWhileFreshAdvances;
var
  Reason: string;
  Session: TTyDesignerSession;
begin
  Session := NewLoadedSession('session-7');
  try
    AssertFalse('a frame for another design revision refuses',
      Session.TryAcceptFrame(0, 1, 'frame-x', Reason));
    AssertTrue('the refusal names DesignRevision',
      Pos('DesignRevision', Reason) > 0);
    AssertEquals('a refused frame keeps the last preview', 'frame-1',
      Session.Preview);
    AssertFalse('a frame behind the accepted generation refuses',
      Session.TryAcceptFrame(1, 0, 'frame-x', Reason));
    AssertTrue('the refusal names FrameGeneration',
      Pos('FrameGeneration', Reason) > 0);
    AssertTrue('a frame for the current design advances',
      Session.TryAcceptFrame(1, 2, 'frame-2', Reason));
    AssertEquals('the accepted frame advances the generation', Int64(2),
      Session.FrameGeneration);
    AssertEquals('the accepted frame replaces the preview', 'frame-2',
      Session.Preview);
    AssertTrue('a repaint at the same generation still applies',
      Session.TryAcceptFrame(1, 2, 'frame-2b', Reason));
    AssertEquals('the repaint replaces the preview', 'frame-2b',
      Session.Preview);
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.InvalidLfmKeepsLastValidPreview;
var
  Session: TTyDesignerSession;
begin
  Session := NewLoadedSession('session-7');
  try
    AssertTrue('a valid lfm text applies',
      Session.ApplyLfm(ValidLfmOne, 5));
    AssertTrue('the valid lfm keeps the session ready',
      Session.State = dssReady);
    AssertFalse('an invalid lfm text never applies',
      Session.ApplyLfm('this is not lfm', 6));
    AssertTrue('an invalid lfm degrades the session',
      Session.State = dssDegraded);
    AssertTrue('the invalid lfm names the defect',
      Pos('invalid', Session.LastReason) > 0);
    AssertEquals('the last valid preview is kept', 'frame-1',
      Session.Preview);
    AssertTrue('the preview stays marked valid', Session.PreviewValid);
    AssertTrue('a valid lfm text recovers',
      Session.ApplyLfm(ValidLfmTwo, 6));
    AssertTrue('the recovered text resynchronizes the session',
      Session.State = dssResynchronizing);
    AssertEquals('the recovered text advances the lfm version', Int64(6),
      Session.LfmVersion);
    Session.FinishResynchronize(2, 2, 'frame-2');
    AssertTrue('the resynchronized session is ready again',
      Session.State = dssReady);
    AssertEquals('the fresh frame replaces the kept preview', 'frame-2',
      Session.Preview);
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.OfferedStaleRequestRefusesThroughProtocol;
var
  Fresh, Request: TTyDesignerRequest;
  Reason: string;
  Session: TTyDesignerSession;
begin
  Session := NewLoadedSession('session-7');
  try
    Request := Default(TTyDesignerRequest);
    Request.Verb := dsvPrepare;
    Request.SessionId := 'session-7';
    Request.SessionGeneration := 0;
    Request.LfmDocumentVersion := 5;
    Request.DesignRevision := 1;
    Request.FrameGeneration := 1;
    AssertFalse('an older generation refuses before send',
      Session.OfferRequest(Request, Reason));
    AssertTrue('the refusal names SessionGeneration',
      Pos('SessionGeneration', Reason) > 0);
    Request.SessionGeneration := Session.Generation;
    Request.SessionId := 'session-other';
    AssertFalse('a mismatched session refuses before send',
      Session.OfferRequest(Request, Reason));
    AssertTrue('the refusal names SessionId',
      Pos('SessionId', Reason) > 0);
    Fresh := Default(TTyDesignerRequest);
    Fresh.Verb := dsvPrepare;
    Fresh.SessionId := 'session-7';
    Fresh.SessionGeneration := Session.Generation;
    Fresh.LfmDocumentVersion := 5;
    Fresh.DesignRevision := 1;
    Fresh.FrameGeneration := 1;
    AssertTrue('a fresh request is offered to the host',
      Session.OfferRequest(Fresh, Reason));
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.SessionStatesCarryDistinctNames;
var
  First, Second: TTyDesignerSessionState;
begin
  AssertEquals('closed names itself', 'Closed',
    DesignerSessionStateName(dssClosed));
  AssertEquals('provisioning names itself', 'Provisioning',
    DesignerSessionStateName(dssProvisioning));
  AssertEquals('loading names itself', 'Loading',
    DesignerSessionStateName(dssLoading));
  AssertEquals('ready names itself', 'Ready',
    DesignerSessionStateName(dssReady));
  AssertEquals('gesture names itself', 'Gesture',
    DesignerSessionStateName(dssGesture));
  AssertEquals('resynchronizing names itself', 'Resynchronizing',
    DesignerSessionStateName(dssResynchronizing));
  AssertEquals('degraded names itself', 'Degraded',
    DesignerSessionStateName(dssDegraded));
  AssertEquals('disconnected names itself', 'Disconnected',
    DesignerSessionStateName(dssDisconnected));
  AssertEquals('restarting names itself', 'Restarting',
    DesignerSessionStateName(dssRestarting));
  AssertEquals('failed names itself', 'Failed',
    DesignerSessionStateName(dssFailed));
  AssertEquals('unresolved names itself', 'Unresolved',
    DesignerSessionStateName(dssUnresolved));
  for First := Low(TTyDesignerSessionState) to
    Pred(High(TTyDesignerSessionState)) do
    for Second := Succ(First) to High(TTyDesignerSessionState) do
      AssertTrue('every state name is distinct',
        DesignerSessionStateName(First) <>
        DesignerSessionStateName(Second));
end;

procedure TDesignerSessionTests.MissingKeepsPreviewPlusNamesTheClass;
var
  Session: TTyDesignerSession;
begin
  Session := NewLoadedSession('session-7');
  try
    AssertTrue('a valid lfm text applies',
      Session.ApplyLfm(ValidLfmOne, 5));
    Session.NoteMissing('TNoSuchClass',
      'the lfm names a missing component class "TNoSuchClass".');
    AssertTrue('a missing class enters unresolved',
      Session.State = dssUnresolved);
    AssertEquals('the missing class is recorded', 'TNoSuchClass',
      Session.MissingClass);
    AssertTrue('the reason names the class',
      Pos('TNoSuchClass', Session.LastReason) > 0);
    AssertEquals('the last valid preview is kept', 'frame-1',
      Session.Preview);
    AssertTrue('the preview stays marked valid', Session.PreviewValid);
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.ResolveReentersLoading;
var
  Session: TTyDesignerSession;
begin
  Session := NewLoadedSession('session-7');
  try
    Session.NoteMissing('TNoSuchClass',
      'the lfm names a missing component class "TNoSuchClass".');
    Session.ResolveMissing(6);
    AssertTrue('a resolve re-enters loading',
      Session.State = dssLoading);
    AssertEquals('the missing class is cleared', '', Session.MissingClass);
    AssertEquals('the lfm version advances', Int64(6), Session.LfmVersion);
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.ReopenReentersLoadingOnTheNewGeneration;
var
  Cancelled: string;
  Session: TTyDesignerSession;
begin
  Session := NewLoadedSession('session-7');
  try
    AssertTrue('the reopen succeeds',
      Session.ReopenOnGeneration(ButtonProfileKeyForSession, 6,
        Cancelled));
    AssertTrue('a reopen re-enters loading', Session.State = dssLoading);
    AssertEquals('the reopen carries the new key', ButtonProfileKeyForSession,
      Session.ProfileKey);
    AssertEquals('the lfm version advances', Int64(6), Session.LfmVersion);
    AssertEquals('the session keeps its identity', 'session-7',
      Session.SessionId);
  finally
    Session.Free;
  end;
end;

procedure TDesignerSessionTests.TransientGestureCancelsByNameWhileCommittedStays;
var
  Cancelled: string;
  Session: TTyDesignerSession;
begin
  Session := NewLoadedSession('session-7');
  try
    AssertTrue('a valid lfm text applies',
      Session.ApplyLfm(ValidLfmOne, 5));
    Session.FinishResynchronize(2, 2, 'frame-2');
    Session.BeginNamedGesture('gesture-1');
    AssertTrue('the gesture is active', Session.State = dssGesture);
    AssertTrue('the reopen succeeds',
      Session.ReopenOnGeneration(ButtonProfileKeyForSession, 6,
        Cancelled));
    AssertEquals('the transient gesture cancels by name', 'gesture-1',
      Cancelled);
    AssertTrue('a reopen re-enters loading', Session.State = dssLoading);
    AssertEquals('the committed document stays untouched', ValidLfmOne,
      Session.LastValidLfm);
  finally
    Session.Free;
  end;
end;

initialization
  RegisterTest(TDesignerSessionTests);

end.
