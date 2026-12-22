unit test_designerhost;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.process, tyfpcode.design.protocol,
  tyfpcode.designerhost.engine;

type
  TDesignerHostTests = class(TTestCase)
  private
    FEngine: TTyDesignerHostEngine;
    function M19Lfm: string;
    function RunHost(const AArguments: array of string; out AOutput: string;
      out AExitCode: Integer): Boolean;
    function DesignerHostBinaryPath: string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure LfmLoadsToARealRoot;
    procedure FrameAndSceneCarryMatchingRevisions;
    procedure PrepareCarriesTheBaseVersion;
    procedure SelectIsAnswered;
    procedure MoveIsAnsweredWithNewBounds;
    procedure SetPropIsAnsweredWithNewValue;
    procedure CreateStreamsANewRealButton;
    procedure CreateWithUnknownClassRefusesByName;
    procedure ResizePersistsNewBounds;
    procedure DeleteRemovesTheNamedComponent;
    procedure InspectorCarriesTheCommonAllowlist;
    procedure UnknownPropertyRefusesByName;
    procedure RenameStreamsTheNewName;
    procedure RenameDuplicateRefusesByName;
    procedure RenameRootRefusesByName;
    procedure EventsListNamesOnClick;
    procedure AssignStreamsHandlerAndReloads;
    procedure AssignUnknownEventRefusesByName;
    procedure MissingClassRefusesNamingTheClass;
    procedure StaleRequestRefusesByName;
    procedure SelfTestProvesRealRootAndRoundtrip;
    procedure CrashFlagExitsNonzero;
  end;

implementation

uses
  test_support;

const
  BaseProfileKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';
  HostReplyTimeoutMs = QWord(30000);

function TDesignerHostTests.DesignerHostBinaryPath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'tyfpcode-designerhost.exe';
end;

function TDesignerHostTests.M19Lfm: string;
begin
  Result := DesignerHostDefaultLfm;
end;

function TDesignerHostTests.RunHost(const AArguments: array of string;
  out AOutput: string; out AExitCode: Integer): Boolean;
var
  Index: Integer;
  Session: TProcessSession;
  Spec: TProcessSpec;
  Deadline: QWord;
begin
  AOutput := '';
  AExitCode := 0;
  Session := TProcessSession.Create;
  try
    Spec.Executable := DesignerHostBinaryPath;
    SetLength(Spec.Arguments, Length(AArguments));
    for Index := 0 to High(AArguments) do
      Spec.Arguments[Index] := AArguments[Index];
    Spec.WorkingDirectory := ExtractFileDir(DesignerHostBinaryPath);
    Spec.MaxBufferedBytes := 0;
    Spec.KeepInputOpen := False;
    SetLength(Spec.Environment, 0);
    Session.Start(Spec);
    Deadline := GetTickCount64 + HostReplyTimeoutMs;
    while Session.Running and (GetTickCount64 < Deadline) do
    begin
      Session.Poll;
      Sleep(5);
    end;
    Session.Poll;
    Result := not Session.Running;
    if Result then
    begin
      AOutput := string(Session.StdOutText);
      AExitCode := Session.ExitCode;
    end;
  finally
    Session.Free;
  end;
end;

procedure TDesignerHostTests.SetUp;
begin
  inherited SetUp;
  FEngine := TTyDesignerHostEngine.Create('session-1', 1, BaseProfileKey);
end;

procedure TDesignerHostTests.TearDown;
begin
  FEngine.Free;
  FEngine := nil;
  inherited TearDown;
end;

procedure TDesignerHostTests.LfmLoadsToARealRoot;
var
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  AssertTrue('a real root is constructed', FEngine.HasRoot);
  AssertEquals('the root is a TTyForm', 'TTyForm', FEngine.RootClassName);
  AssertEquals('the root keeps its name', 'M19Form', FEngine.RootName);
  AssertEquals('the root keeps its width', 480, FEngine.RootWidth);
  AssertEquals('the root keeps its height', 320, FEngine.RootHeight);
  AssertEquals('the non-built-in child is constructed', 1,
    FEngine.ChildCount);
  AssertEquals('the child is a TATButton', 'TATButton',
    FEngine.ChildClassName(0));
  AssertEquals('the child keeps its name', 'M19Button',
    FEngine.ChildName(0));
  AssertEquals('the child is reachable by name', 'TATButton',
    FEngine.FindChildClass('M19Button'));
end;

procedure TDesignerHostTests.FrameAndSceneCarryMatchingRevisions;
var
  FramePayload, ScenePayload: string;
  FrameResponse, SceneResponse: TTyDesignerResponse;
  Request: TTyDesignerRequest;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvFrame;
  Request.Correlation := 11;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  FrameResponse := FEngine.Handle(Request);
  AssertEquals('a frame is answered', Ord(dvoOk),
    Ord(FrameResponse.Outcome));
  Request.Verb := dsvScene;
  Request.Correlation := 12;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  SceneResponse := FEngine.Handle(Request);
  AssertEquals('a scene is answered', Ord(dvoOk),
    Ord(SceneResponse.Outcome));
  AssertEquals('frame and scene share the design revision',
    FrameResponse.DesignRevision, SceneResponse.DesignRevision);
  AssertEquals('frame and scene share the frame generation',
    FrameResponse.FrameGeneration, SceneResponse.FrameGeneration);
  AssertEquals('the design revision matches the frame generation',
    FrameResponse.DesignRevision, FrameResponse.FrameGeneration);
  FramePayload := FrameResponse.Payload;
  ScenePayload := SceneResponse.Payload;
  AssertTrue('the frame names the revision',
    Pos(IntToStr(FrameResponse.DesignRevision), FramePayload) > 0);
  AssertTrue('the scene names the revision',
    Pos(IntToStr(SceneResponse.DesignRevision), ScenePayload) > 0);
  AssertTrue('the scene names the real root',
    Pos('TTyForm', ScenePayload) > 0);
  AssertTrue('the scene names the third-party child',
    Pos('TATButton', ScenePayload) > 0);
end;

procedure TDesignerHostTests.PrepareCarriesTheBaseVersion;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvPrepare;
  Request.Correlation := 21;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Payload := M19Lfm;
  Response := FEngine.Handle(Request);
  AssertEquals('a fresh prepare is accepted', Ord(dvoOk),
    Ord(Response.Outcome));
  AssertEquals('the prepare carries the base version', Int64(7),
    Response.LfmDocumentVersion);
  Request.Correlation := 22;
  Request.LfmDocumentVersion := 6;
  Response := FEngine.Handle(Request);
  AssertEquals('a stale prepare refuses', Ord(dvoStale),
    Ord(Response.Outcome));
  AssertTrue('the refusal says stale', Pos('stale', Response.Reason) > 0);
  AssertTrue('the refusal names LfmDocumentVersion',
    Pos('LfmDocumentVersion', Response.Reason) > 0);
end;

procedure TDesignerHostTests.SelectIsAnswered;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvSelect;
  Request.Correlation := 31;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Response := FEngine.Handle(Request);
  AssertEquals('a known component selects', Ord(dvoOk),
    Ord(Response.Outcome));
  AssertEquals('the selection is remembered', 'M19Button',
    FEngine.SelectedComponent);
  Request.Correlation := 32;
  Request.Component := 'MissingButton';
  Response := FEngine.Handle(Request);
  AssertEquals('an unknown component is a protocol error',
    Ord(dvoProtocolError), Ord(Response.Outcome));
end;

procedure TDesignerHostTests.MoveIsAnsweredWithNewBounds;
var
  Moved: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvMove;
  Request.Correlation := 41;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Request.DeltaX := 8;
  Request.DeltaY := 12;
  Response := FEngine.Handle(Request);
  AssertEquals('a move is prepared', Ord(dvoOk), Ord(Response.Outcome));
  AssertEquals('the move carries the base version', Int64(7),
    Response.LfmDocumentVersion);
  Moved := Response.Payload;
  AssertTrue('the moved lfm still names the button',
    Pos('M19Button', Moved) > 0);
  AssertTrue('the moved left is streamed', Pos('32', Moved) > 0);
  AssertTrue('the moved top is streamed', Pos('36', Moved) > 0);
  AssertEquals('a move advances the design revision', Int64(2),
    Response.DesignRevision);
  AssertEquals('a move keeps the generations matched',
    Response.DesignRevision, Response.FrameGeneration);
end;

procedure TDesignerHostTests.SetPropIsAnsweredWithNewValue;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvSetProp;
  Request.Correlation := 51;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Request.PropertyName := 'Caption';
  Request.PropertyValue := 'Moved';
  Response := FEngine.Handle(Request);
  AssertEquals('a property change is prepared', Ord(dvoOk),
    Ord(Response.Outcome));
  AssertTrue('the new value is streamed',
    Pos('Moved', Response.Payload) > 0);
  AssertEquals('a property change keeps the generations matched',
    Response.DesignRevision, Response.FrameGeneration);
  Request.Correlation := 52;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.PropertyName := 'NoSuchProperty';
  Request.PropertyValue := '1';
  Response := FEngine.Handle(Request);
  AssertEquals('an unknown property is a protocol error',
    Ord(dvoProtocolError), Ord(Response.Outcome));
end;

procedure TDesignerHostTests.CreateStreamsANewRealButton;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvCreate;
  Request.Correlation := 71;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button2';
  Request.PropertyValue := 'TATButton';
  Request.ParentName := 'M19Form';
  Response := FEngine.Handle(Request);
  AssertEquals('a create is answered', Ord(dvoOk), Ord(Response.Outcome));
  AssertTrue('the new button streams', Pos('M19Button2', Response.Payload) > 0);
  AssertTrue('the new button streams its class', Pos('TATButton', Response.Payload) > 0);
  AssertEquals('a create advances the design revision', Int64(2), Response.DesignRevision);
  AssertEquals('a create keeps the generations matched', Response.DesignRevision, Response.FrameGeneration);
  AssertEquals('the engine holds both buttons', 2, FEngine.ChildCount);
end;

procedure TDesignerHostTests.CreateWithUnknownClassRefusesByName;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvCreate;
  Request.Correlation := 72;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'MysteryWidget';
  Request.PropertyValue := 'TNoSuchClass';
  Request.ParentName := 'M19Form';
  Response := FEngine.Handle(Request);
  AssertEquals('an unknown class is a protocol error', Ord(dvoProtocolError), Ord(Response.Outcome));
  AssertTrue('the refusal names the class', Pos('TNoSuchClass', Response.Reason) > 0);
  AssertEquals('no half-created component stays', 1, FEngine.ChildCount);
end;

procedure TDesignerHostTests.ResizePersistsNewBounds;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvResize;
  Request.Correlation := 73;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Request.Width := 200;
  Request.Height := 60;
  Response := FEngine.Handle(Request);
  AssertEquals('a resize is answered', Ord(dvoOk), Ord(Response.Outcome));
  AssertTrue('the new width streams', Pos('200', Response.Payload) > 0);
  AssertTrue('the new height streams', Pos('60', Response.Payload) > 0);
  AssertEquals('a resize advances the design revision', Int64(2), Response.DesignRevision);
end;

procedure TDesignerHostTests.DeleteRemovesTheNamedComponent;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvDelete;
  Request.Correlation := 74;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Response := FEngine.Handle(Request);
  AssertEquals('a delete is answered', Ord(dvoOk), Ord(Response.Outcome));
  AssertEquals('the button is gone', 0, FEngine.ChildCount);
  AssertEquals('a delete advances the design revision', Int64(2), Response.DesignRevision);
  Request.Correlation := 75;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Response := FEngine.Handle(Request);
  AssertEquals('deleting the root refuses', Ord(dvoProtocolError), Ord(Response.Outcome));
  Request.Correlation := 76;
  Request.Component := 'M19Form';
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Response := FEngine.Handle(Request);
  AssertEquals('deleting the missing name refuses', Ord(dvoProtocolError), Ord(Response.Outcome));
end;

procedure TDesignerHostTests.InspectorCarriesTheCommonAllowlist;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvInspector;
  Request.Correlation := 77;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Response := FEngine.Handle(Request);
  AssertEquals('an inspector read is answered', Ord(dvoOk), Ord(Response.Outcome));
  AssertTrue('the snapshot names the component', Pos('M19Button', Response.Payload) > 0);
  AssertTrue('the snapshot carries Caption', Pos('Caption', Response.Payload) > 0);
  AssertTrue('the snapshot carries the revision', Pos(IntToStr(FEngine.DesignRevision), Response.Payload) > 0);
end;

procedure TDesignerHostTests.UnknownPropertyRefusesByName;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvSetProp;
  Request.Correlation := 78;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Request.PropertyName := 'OnClickHandler';
  Request.PropertyValue := 'DoIt';
  Response := FEngine.Handle(Request);
  AssertEquals('an unlisted property refuses', Ord(dvoProtocolError), Ord(Response.Outcome));
  AssertTrue('the refusal names the property', Pos('OnClickHandler', Response.Reason) > 0);
end;

procedure TDesignerHostTests.RenameStreamsTheNewName;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvRename;
  Request.Correlation := 81;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Request.NewName := 'M19Accept';
  Response := FEngine.Handle(Request);
  AssertEquals('a rename is answered', Ord(dvoOk), Ord(Response.Outcome));
  AssertTrue('the new name streams', Pos('M19Accept', Response.Payload) > 0);
  AssertEquals('a rename advances the design revision', Int64(2), Response.DesignRevision);
  AssertEquals('the engine resolves the new name', 'TATButton', FEngine.FindChildClass('M19Accept'));
end;

procedure TDesignerHostTests.RenameDuplicateRefusesByName;
var
  CreateRequest, Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  CreateRequest := Default(TTyDesignerRequest);
  CreateRequest.Verb := dsvCreate;
  CreateRequest.Correlation := 82;
  CreateRequest.SessionId := 'session-1';
  CreateRequest.SessionGeneration := 1;
  CreateRequest.LfmDocumentVersion := 7;
  CreateRequest.DesignRevision := FEngine.DesignRevision;
  CreateRequest.FrameGeneration := FEngine.FrameGeneration;
  CreateRequest.Component := 'M19Button2';
  CreateRequest.PropertyValue := 'TATButton';
  CreateRequest.ParentName := 'M19Form';
  Response := FEngine.Handle(CreateRequest);
  AssertEquals('the second button is created', Ord(dvoOk), Ord(Response.Outcome));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvRename;
  Request.Correlation := 83;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Request.NewName := 'M19Button2';
  Response := FEngine.Handle(Request);
  AssertEquals('a duplicate name is a protocol error', Ord(dvoProtocolError), Ord(Response.Outcome));
  AssertTrue('the refusal names the duplicate', Pos('M19Button2', Response.Reason) > 0);
end;

procedure TDesignerHostTests.RenameRootRefusesByName;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvRename;
  Request.Correlation := 84;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Form';
  Request.NewName := 'NewRoot';
  Response := FEngine.Handle(Request);
  AssertEquals('the root rename refuses', Ord(dvoProtocolError), Ord(Response.Outcome));
  AssertTrue('the refusal names the root', Pos('M19Form', Response.Reason) > 0);
end;

procedure TDesignerHostTests.EventsListNamesOnClick;
var
  Decoded: TTyDesignerEventList;
  DecodeReason: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvEvents;
  Request.Correlation := 85;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Response := FEngine.Handle(Request);
  AssertEquals('an events read is answered', Ord(dvoOk), Ord(Response.Outcome));
  AssertTrue('the events list decodes', DecodeDesignerEventList(Response.Payload, Decoded, DecodeReason));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertTrue('OnClick is listed', Pos('OnClick', Response.Payload) > 0);
end;

procedure TDesignerHostTests.AssignStreamsHandlerAndReloads;
var
  AssignRequest: TTyDesignerRequest;
  EventsRequest: TTyDesignerRequest;
  EventsResponse: TTyDesignerResponse;
  ReloadReason: string;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  AssignRequest := Default(TTyDesignerRequest);
  AssignRequest.Verb := dsvAssignEvent;
  AssignRequest.Correlation := 86;
  AssignRequest.SessionId := 'session-1';
  AssignRequest.SessionGeneration := 1;
  AssignRequest.LfmDocumentVersion := 7;
  AssignRequest.DesignRevision := FEngine.DesignRevision;
  AssignRequest.FrameGeneration := FEngine.FrameGeneration;
  AssignRequest.Component := 'M19Button';
  AssignRequest.EventName := 'OnClick';
  AssignRequest.HandlerName := 'M19ButtonClick';
  Response := FEngine.Handle(AssignRequest);
  AssertEquals('an assign is answered', Ord(dvoOk), Ord(Response.Outcome));
  AssertTrue('the handler streams', Pos('M19ButtonClick', Response.Payload) > 0);
  AssertTrue('the event streams', Pos('OnClick', Response.Payload) > 0);
  AssertEquals('an assign advances the design revision', Int64(2), Response.DesignRevision);
  AssertTrue('the assigned lfm reloads clean', FEngine.LoadLfm(Response.Payload, 7, ReloadReason));
  EventsRequest := Default(TTyDesignerRequest);
  EventsRequest.Verb := dsvEvents;
  EventsRequest.Correlation := 87;
  EventsRequest.SessionId := 'session-1';
  EventsRequest.SessionGeneration := 1;
  EventsRequest.LfmDocumentVersion := 7;
  EventsRequest.DesignRevision := FEngine.DesignRevision;
  EventsRequest.FrameGeneration := FEngine.FrameGeneration;
  EventsRequest.Component := 'M19Button';
  EventsResponse := FEngine.Handle(EventsRequest);
  AssertEquals('events still answer', Ord(dvoOk), Ord(EventsResponse.Outcome));
  AssertTrue('the handler is reported', Pos('M19ButtonClick', EventsResponse.Payload) > 0);
end;

procedure TDesignerHostTests.AssignUnknownEventRefusesByName;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvAssignEvent;
  Request.Correlation := 88;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Request.Component := 'M19Button';
  Request.EventName := 'OnNoSuchEvent';
  Request.HandlerName := 'DoIt';
  Response := FEngine.Handle(Request);
  AssertEquals('an unknown event is a protocol error', Ord(dvoProtocolError), Ord(Response.Outcome));
  AssertTrue('the refusal names the event', Pos('OnNoSuchEvent', Response.Reason) > 0);
end;

procedure TDesignerHostTests.MissingClassRefusesNamingTheClass;
var
  MissingLfm: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
begin
  MissingLfm := 'object M19Form: TTyForm' + #13#10 +
    '  Left = 100' + #13#10 +
    '  Height = 320' + #13#10 +
    '  Top = 100' + #13#10 +
    '  Width = 480' + #13#10 +
    '  Caption = ''M19Host''' + #13#10 +
    '  ClientHeight = 320' + #13#10 +
    '  ClientWidth = 480' + #13#10 +
    '  object Ghost: TNoSuchClass' + #13#10 +
    '    Left = 24' + #13#10 +
    '    Top = 24' + #13#10 +
    '    Width = 100' + #13#10 +
    '    Height = 40' + #13#10 +
    '  end' + #13#10 +
    'end' + #13#10;
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvOpen;
  Request.Correlation := 89;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 1;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := 0;
  Request.FrameGeneration := 0;
  Request.Payload := MissingLfm;
  Response := FEngine.Handle(Request);
  AssertEquals('a missing class is a protocol error', Ord(dvoProtocolError), Ord(Response.Outcome));
  AssertTrue('the refusal names the missing class', Pos('missing component class "TNoSuchClass"', Response.Reason) > 0);
end;

procedure TDesignerHostTests.StaleRequestRefusesByName;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertTrue('the m19 lfm loads', FEngine.LoadLfm(M19Lfm, 7, Reason));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvFrame;
  Request.Correlation := 61;
  Request.SessionId := 'session-1';
  Request.SessionGeneration := 0;
  Request.LfmDocumentVersion := 7;
  Request.DesignRevision := FEngine.DesignRevision;
  Request.FrameGeneration := FEngine.FrameGeneration;
  Response := FEngine.Handle(Request);
  AssertEquals('an older generation refuses', Ord(dvoStale),
    Ord(Response.Outcome));
  AssertTrue('the refusal names SessionGeneration',
    Pos('SessionGeneration', Response.Reason) > 0);
end;

procedure TDesignerHostTests.SelfTestProvesRealRootAndRoundtrip;
var
  Finished: Boolean;
  Output: string;
  ExitCode: Integer;
begin
  AssertTrue('the designer host binary must exist: ' +
    DesignerHostBinaryPath, FileExists(DesignerHostBinaryPath));
  Finished := RunHost(['--selftest'], Output, ExitCode);
  AssertTrue('the self test finishes', Finished);
  AssertEquals('the self test exits zero', 0, ExitCode);
  AssertTrue('the self test builds a real TTyForm',
    Pos('class=TTyForm', Output) > 0);
  AssertTrue('the self test builds the third-party button',
    Pos('class=TATButton', Output) > 0);
  AssertTrue('the lfm round-trips', Pos('ROUNDTRIP MATCH', Output) > 0);
  AssertTrue('frame and scene revisions match',
    Pos('match=TRUE', Output) > 0);
  AssertTrue('each control of a form gets its window once: ' + Output,
    Pos('WINDOWS built=1', Output) > 0);
end;

procedure TDesignerHostTests.CrashFlagExitsNonzero;
var
  Finished: Boolean;
  Output: string;
  ExitCode: Integer;
begin
  AssertTrue('the designer host binary must exist: ' +
    DesignerHostBinaryPath, FileExists(DesignerHostBinaryPath));
  Finished := RunHost(['--crash'], Output, ExitCode);
  AssertTrue('the crash run finishes', Finished);
  AssertTrue('the crash flag exits nonzero', ExitCode <> 0);
end;

initialization
  RegisterTest(TDesignerHostTests);

end.
