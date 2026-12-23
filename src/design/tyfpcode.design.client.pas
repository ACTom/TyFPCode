unit tyfpcode.design.client;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.design.protocol;

type
  TTyDesignerResponseEvent = procedure(Sender: TObject;
    AVerb: TTyDesignerVerb;
    const AResponse: TTyDesignerResponse) of object;

  TTyDesignerPending = record
    Correlation: Int64;
    Verb: TTyDesignerVerb;
    LfmDocumentVersion: Int64;
  end;

  TTyDesignerProfileSlot = record
    Key: string;
    HostPath: string;
  end;

  TTyDesignerClient = class
  private
    FActiveProfileKey: string;
    FBuffer: string;
    FDesignRevision: Int64;
    FDroppedStale: Integer;
    FAsked: Boolean;
    FExited: Boolean;
    FFrameGeneration: Int64;
    FHostPath: string;
    FLastRefusal: string;
    FLfmDocumentVersion: Int64;
    FNextCorrelation: Int64;
    FOnRequest: TNotifyEvent;
    FOnResponse: TTyDesignerResponseEvent;
    FPath: string;
    FPending: array of TTyDesignerPending;
    FPreviousProfileKey: string;
    FProcesses: ITyProcessFactory;
    FProfiles: array of TTyDesignerProfileSlot;
    FRestarts: Integer;
    FRunner: ITyProcessRunner;
    FSessionGeneration: Int64;
    FSessionId: string;
    FStarted: Boolean;
    function EnsureHost: Boolean;
    function HostPathFor(const AKey: string): string;
    function IndexOfPending(ACorrelation: Int64): Integer;
    function IndexOfProfile(const AKey: string): Integer;
    function NextCorrelation: Int64;
    function Send(var ARequest: TTyDesignerRequest): Int64;
    function SpecForHost: TProcessSpec;
    function StaleRefuses(var ARequest: TTyDesignerRequest;
      out AResult: Int64): Boolean;
    procedure DispatchLine(const ALine: string);
    procedure DropPending;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure RememberProfile(const AKey, AHostPath: string);
    procedure RestartHost;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AHostPath, ASessionId, AProfileKey: string);
    destructor Destroy; override;
    function BuildProfile(const AKey, AHostPath: string): Boolean;
    function IsRunning: Boolean;
    function OpenForm(const APath: string; ALfmVersion: Int64): Int64;
    function CreateComponent(const AComponent, AClassName,
      AParentName: string; ABaseLfmVersion: Int64): Int64;
    function DeleteComponent(const AComponent: string;
      ABaseLfmVersion: Int64): Int64;
    function ResizeComponent(const AComponent: string; AWidth,
      AHeight: Integer; ABaseLfmVersion: Int64): Int64;
    function RenameComponent(const AComponent, ANewName: string;
      ABaseLfmVersion: Int64): Int64;
    function RequestEvents(const AComponent: string;
      ABaseLfmVersion: Int64): Int64;
    function AssignEvent(const AComponent, AEventName, AHandlerName: string;
      ABaseLfmVersion: Int64): Int64;
    function ClearEvent(const AComponent, AEventName: string;
      ABaseLfmVersion: Int64): Int64;
    function RequestInspector(const AComponent: string): Int64;
    function BeginGesture(const AGestureId, AOperation: string;
      ABaseLfmVersion: Int64): Int64;
    function UpdateGesture(const AGestureId, AOperation: string;
      ADeltaX, ADeltaY: Integer; ABaseLfmVersion: Int64): Int64;
    function AbortGesture(const AGestureId: string): Int64;
    function PendingCount: Integer;
    function PrepareLfm(const APayload: string;
      ABaseLfmVersion: Int64): Int64;
    function PrepareMove(const AComponent: string; ADeltaX, ADeltaY: Integer;
      ABaseLfmVersion: Int64): Int64;
    function PrepareSetProp(const AComponent, APropertyName,
      APropertyValue: string; ABaseLfmVersion: Int64): Int64;
    function RequestFrame: Int64;
    function RequestScene: Int64;
    function RollbackProfile: Boolean;
    function SelectComponent(const AComponent: string): Int64;
    function SwitchProfile(const AKey: string): Boolean;
    function ActivateGeneration(const ANewKey, ABaseKey: string;
      AHealthy: Boolean; out AReason: string): Boolean;
    procedure NoteLfmChanged(ANewVersion: Int64);
    procedure Poll;
    procedure Stop;
    procedure WarmHost;
    property ActiveProfileKey: string read FActiveProfileKey;
    property DesignRevision: Int64 read FDesignRevision;
    property DroppedStale: Integer read FDroppedStale;
    property FrameGeneration: Int64 read FFrameGeneration;
    property HostPath: string read FHostPath;
    property LastRefusal: string read FLastRefusal;
    property LfmDocumentVersion: Int64 read FLfmDocumentVersion;
    property OnRequest: TNotifyEvent read FOnRequest write FOnRequest;
    property OnResponse: TTyDesignerResponseEvent read FOnResponse
      write FOnResponse;
    property PreviousProfileKey: string read FPreviousProfileKey;
    property Restarts: Integer read FRestarts;
    property SessionGeneration: Int64 read FSessionGeneration;
    property SessionId: string read FSessionId;
  end;

implementation

constructor TTyDesignerClient.Create(const AProcesses: ITyProcessFactory;
  const AHostPath, ASessionId, AProfileKey: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FHostPath := AHostPath;
  FSessionId := ASessionId;
  if FSessionId = '' then
    FSessionId := 'designer-' + IntToStr(GetTickCount64);
  FActiveProfileKey := AProfileKey;
  FSessionGeneration := 1;
  if TTyDesignerProtocol.ProfileKeyIsValid(AProfileKey) and
    (AHostPath <> '') then
    RememberProfile(AProfileKey, AHostPath);
end;

destructor TTyDesignerClient.Destroy;
begin
  Stop;
  FRunner := nil;
  FProcesses := nil;
  inherited Destroy;
end;

function TTyDesignerClient.SpecForHost: TProcessSpec;

  procedure Add(const AValue: string);
  begin
    SetLength(Result.Arguments, Length(Result.Arguments) + 1);
    Result.Arguments[High(Result.Arguments)] := AValue;
  end;

begin
  Result.Executable := HostPathFor(FActiveProfileKey);
  SetLength(Result.Arguments, 0);
  Add('--session=' + FSessionId);
  Add('--generation=' + IntToStr(FSessionGeneration));
  if FActiveProfileKey <> '' then
    Add('--profile=' + FActiveProfileKey);
  Result.WorkingDirectory := '';
  Result.MaxBufferedBytes := 0;
  Result.KeepInputOpen := True;
end;

function TTyDesignerClient.HostPathFor(const AKey: string): string;
var
  Index: Integer;
begin
  Index := IndexOfProfile(AKey);
  if (Index >= 0) and (FProfiles[Index].HostPath <> '') then
    Exit(FProfiles[Index].HostPath);
  Result := FHostPath;
end;

function TTyDesignerClient.IndexOfProfile(const AKey: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FProfiles) do
    if FProfiles[Index].Key = AKey then
      Exit(Index);
  Result := -1;
end;

procedure TTyDesignerClient.RememberProfile(const AKey,
  AHostPath: string);
var
  Index: Integer;
begin
  Index := IndexOfProfile(AKey);
  if Index >= 0 then
  begin
    FProfiles[Index].HostPath := AHostPath;
    Exit;
  end;
  SetLength(FProfiles, Length(FProfiles) + 1);
  FProfiles[High(FProfiles)].Key := AKey;
  FProfiles[High(FProfiles)].HostPath := AHostPath;
end;

procedure TTyDesignerClient.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AIsStdErr then
    Exit;
  FBuffer := FBuffer + string(AText);
end;

procedure TTyDesignerClient.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
end;

function TTyDesignerClient.EnsureHost: Boolean;
begin
  Result := False;
  if Assigned(FRunner) and not FExited and FRunner.IsRunning then
    Exit(True);
  DropPending;
  FBuffer := '';
  FExited := False;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  FRunner.Start(SpecForHost);
  FStarted := True;
  Result := True;
end;

procedure TTyDesignerClient.RestartHost;
begin
  Stop;
  if not FStarted then
    Exit;
  Inc(FRestarts);
  Inc(FSessionGeneration);
  DropPending;
  FBuffer := '';
  FExited := False;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  FRunner.Start(SpecForHost);
end;

function TTyDesignerClient.IsRunning: Boolean;
begin
  Result := Assigned(FRunner) and not FExited and FRunner.IsRunning;
end;

function TTyDesignerClient.NextCorrelation: Int64;
begin
  Inc(FNextCorrelation);
  Result := FNextCorrelation;
end;

function TTyDesignerClient.IndexOfPending(ACorrelation: Int64): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FPending) do
    if FPending[Index].Correlation = ACorrelation then
      Exit(Index);
  Result := -1;
end;

function TTyDesignerClient.PendingCount: Integer;
begin
  Result := Length(FPending);
end;

procedure TTyDesignerClient.DropPending;
begin
  SetLength(FPending, 0);
end;

function TTyDesignerClient.Send(var ARequest: TTyDesignerRequest): Int64;
begin
  Result := 0;
  Poll;
  if not EnsureHost then
    Exit;
  ARequest.Correlation := NextCorrelation;
  ARequest.SessionId := FSessionId;
  ARequest.SessionGeneration := FSessionGeneration;
  SetLength(FPending, Length(FPending) + 1);
  FPending[High(FPending)].Correlation := ARequest.Correlation;
  FPending[High(FPending)].Verb := ARequest.Verb;
  FPending[High(FPending)].LfmDocumentVersion :=
    ARequest.LfmDocumentVersion;
  FAsked := True;
  FRunner.WriteLine(ARequest.Encode);
  Result := ARequest.Correlation;
  if Assigned(FOnRequest) then
    FOnRequest(Self);
end;

procedure TTyDesignerClient.DispatchLine(const ALine: string);
var
  Index: Integer;
  Pending: TTyDesignerPending;
  Reason: string;
  Response: TTyDesignerResponse;
begin
  if not DecodeDesignerResponse(ALine, Response, Reason) then
    Exit;
  Index := IndexOfPending(Response.Correlation);
  if Index < 0 then
    Exit;
  Pending := FPending[Index];
  for Index := Index to High(FPending) - 1 do
    FPending[Index] := FPending[Index + 1];
  SetLength(FPending, Length(FPending) - 1);
  if Pending.LfmDocumentVersion <> FLfmDocumentVersion then
  begin
    Inc(FDroppedStale);
    Exit;
  end;
  if Response.Outcome = dvoOk then
  begin
    if Response.DesignRevision > FDesignRevision then
      FDesignRevision := Response.DesignRevision;
    if Response.FrameGeneration > FFrameGeneration then
      FFrameGeneration := Response.FrameGeneration;
  end;
  if Assigned(FOnResponse) then
    FOnResponse(Self, Pending.Verb, Response);
end;

procedure TTyDesignerClient.Poll;
var
  Cut: Integer;
  Line: string;
begin
  if Assigned(FRunner) then
    FRunner.Poll;
  repeat
    Cut := Pos(#10, FBuffer);
    if Cut = 0 then
      Break;
    Line := Copy(FBuffer, 1, Cut - 1);
    Delete(FBuffer, 1, Cut);
    Line := StringReplace(Line, #13, '', [rfReplaceAll]);
    if Trim(Line) <> '' then
      DispatchLine(Line);
  until False;
  if FStarted and FExited and FAsked then
    RestartHost;
end;

procedure TTyDesignerClient.Stop;
begin
  if Assigned(FRunner) and FRunner.IsRunning then
    FRunner.RequestStop;
  FRunner := nil;
  FExited := True;
end;

procedure TTyDesignerClient.WarmHost;
begin
  EnsureHost;
end;

function TTyDesignerClient.OpenForm(const APath: string;
  ALfmVersion: Int64): Int64;
var
  Request: TTyDesignerRequest;
begin
  FPath := APath;
  FLfmDocumentVersion := ALfmVersion;
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvOpen;
  Request.LfmDocumentVersion := ALfmVersion;
  Request.DesignRevision := FDesignRevision;
  Request.FrameGeneration := FFrameGeneration;
  Request.Path := APath;
  Request.ProfileKey := FActiveProfileKey;
  Result := Send(Request);
end;

function TTyDesignerClient.RequestFrame: Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvFrame;
  Request.LfmDocumentVersion := FLfmDocumentVersion;
  Request.DesignRevision := FDesignRevision;
  Request.FrameGeneration := FFrameGeneration;
  Request.Path := FPath;
  Request.ProfileKey := FActiveProfileKey;
  Result := Send(Request);
end;

function TTyDesignerClient.RequestScene: Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvScene;
  Request.LfmDocumentVersion := FLfmDocumentVersion;
  Request.DesignRevision := FDesignRevision;
  Request.FrameGeneration := FFrameGeneration;
  Request.Path := FPath;
  Request.ProfileKey := FActiveProfileKey;
  Result := Send(Request);
end;

function TTyDesignerClient.SelectComponent(const AComponent: string): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvSelect;
  Request.LfmDocumentVersion := FLfmDocumentVersion;
  Request.DesignRevision := FDesignRevision;
  Request.FrameGeneration := FFrameGeneration;
  Request.Path := FPath;
  Request.Component := AComponent;
  Request.ProfileKey := FActiveProfileKey;
  Result := Send(Request);
end;

function TTyDesignerClient.StaleRefuses(var ARequest: TTyDesignerRequest;
  out AResult: Int64): Boolean;
var
  Reason: string;
begin
  ARequest.SessionId := FSessionId;
  ARequest.SessionGeneration := FSessionGeneration;
  ARequest.DesignRevision := FDesignRevision;
  ARequest.FrameGeneration := FFrameGeneration;
  ARequest.Path := FPath;
  ARequest.ProfileKey := FActiveProfileKey;
  if TTyDesignerProtocol.IsStaleRequest(ARequest, FSessionId,
    FSessionGeneration, FLfmDocumentVersion, FDesignRevision,
    FFrameGeneration, Reason) then
  begin
    FLastRefusal := Reason;
    AResult := 0;
    Exit(True);
  end;
  Result := False;
end;

function TTyDesignerClient.CreateComponent(const AComponent, AClassName,
  AParentName: string; ABaseLfmVersion: Int64): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvCreate;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.Component := AComponent;
  Request.PropertyValue := AClassName;
  Request.ParentName := AParentName;
  if StaleRefuses(Request, Result) then
    Exit;
  Result := Send(Request);
end;

function TTyDesignerClient.DeleteComponent(const AComponent: string;
  ABaseLfmVersion: Int64): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvDelete;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.Component := AComponent;
  if StaleRefuses(Request, Result) then
    Exit;
  Result := Send(Request);
end;

function TTyDesignerClient.ResizeComponent(const AComponent: string; AWidth,
  AHeight: Integer; ABaseLfmVersion: Int64): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvResize;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.Component := AComponent;
  Request.Width := AWidth;
  Request.Height := AHeight;
  if StaleRefuses(Request, Result) then
    Exit;
  Result := Send(Request);
end;

function TTyDesignerClient.RenameComponent(const AComponent,
  ANewName: string; ABaseLfmVersion: Int64): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvRename;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.Component := AComponent;
  Request.NewName := ANewName;
  if StaleRefuses(Request, Result) then
    Exit;
  Result := Send(Request);
end;

function TTyDesignerClient.RequestEvents(const AComponent: string;
  ABaseLfmVersion: Int64): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvEvents;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.Component := AComponent;
  if StaleRefuses(Request, Result) then
    Exit;
  Result := Send(Request);
end;

function TTyDesignerClient.AssignEvent(const AComponent, AEventName,
  AHandlerName: string; ABaseLfmVersion: Int64): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvAssignEvent;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.Component := AComponent;
  Request.EventName := AEventName;
  Request.HandlerName := AHandlerName;
  if StaleRefuses(Request, Result) then
    Exit;
  Result := Send(Request);
end;

function TTyDesignerClient.ClearEvent(const AComponent,
  AEventName: string; ABaseLfmVersion: Int64): Int64;
begin
  Result := AssignEvent(AComponent, AEventName, '', ABaseLfmVersion);
end;

function TTyDesignerClient.RequestInspector(
  const AComponent: string): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvInspector;
  Request.LfmDocumentVersion := FLfmDocumentVersion;
  Request.Component := AComponent;
  Request.DesignRevision := FDesignRevision;
  Request.FrameGeneration := FFrameGeneration;
  Request.Path := FPath;
  Request.ProfileKey := FActiveProfileKey;
  Result := Send(Request);
end;

function TTyDesignerClient.BeginGesture(const AGestureId,
  AOperation: string; ABaseLfmVersion: Int64): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvGesture;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.GestureId := AGestureId;
  Request.Operation := AOperation;
  if StaleRefuses(Request, Result) then
    Exit;
  Result := Send(Request);
end;

function TTyDesignerClient.UpdateGesture(const AGestureId,
  AOperation: string; ADeltaX, ADeltaY: Integer;
  ABaseLfmVersion: Int64): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvGesture;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.GestureId := AGestureId;
  Request.Operation := AOperation;
  Request.DeltaX := ADeltaX;
  Request.DeltaY := ADeltaY;
  if StaleRefuses(Request, Result) then
    Exit;
  Result := Send(Request);
end;

function TTyDesignerClient.AbortGesture(const AGestureId: string): Int64;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvGesture;
  Request.LfmDocumentVersion := FLfmDocumentVersion;
  Request.GestureId := AGestureId;
  Request.Operation := 'abort';
  Request.DesignRevision := FDesignRevision;
  Request.FrameGeneration := FFrameGeneration;
  Request.Path := FPath;
  Request.ProfileKey := FActiveProfileKey;
  Result := Send(Request);
end;

function TTyDesignerClient.PrepareLfm(const APayload: string;
  ABaseLfmVersion: Int64): Int64;
var
  Reason: string;
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvPrepare;
  Request.SessionId := FSessionId;
  Request.SessionGeneration := FSessionGeneration;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.DesignRevision := FDesignRevision;
  Request.FrameGeneration := FFrameGeneration;
  Request.Path := FPath;
  Request.Payload := APayload;
  Request.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(APayload));
  Request.ProfileKey := FActiveProfileKey;
  if TTyDesignerProtocol.IsStaleRequest(Request, FSessionId,
    FSessionGeneration, FLfmDocumentVersion, FDesignRevision,
    FFrameGeneration, Reason) then
  begin
    FLastRefusal := Reason;
    Exit(0);
  end;
  Result := Send(Request);
end;

function TTyDesignerClient.PrepareMove(const AComponent: string; ADeltaX,
  ADeltaY: Integer; ABaseLfmVersion: Int64): Int64;
var
  Reason: string;
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvMove;
  Request.SessionId := FSessionId;
  Request.SessionGeneration := FSessionGeneration;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.DesignRevision := FDesignRevision;
  Request.FrameGeneration := FFrameGeneration;
  Request.Path := FPath;
  Request.Component := AComponent;
  Request.DeltaX := ADeltaX;
  Request.DeltaY := ADeltaY;
  Request.ProfileKey := FActiveProfileKey;
  if TTyDesignerProtocol.IsStaleRequest(Request, FSessionId,
    FSessionGeneration, FLfmDocumentVersion, FDesignRevision,
    FFrameGeneration, Reason) then
  begin
    FLastRefusal := Reason;
    Exit(0);
  end;
  Result := Send(Request);
end;

function TTyDesignerClient.PrepareSetProp(const AComponent, APropertyName,
  APropertyValue: string; ABaseLfmVersion: Int64): Int64;
var
  Reason: string;
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvSetProp;
  Request.SessionId := FSessionId;
  Request.SessionGeneration := FSessionGeneration;
  Request.LfmDocumentVersion := ABaseLfmVersion;
  Request.DesignRevision := FDesignRevision;
  Request.FrameGeneration := FFrameGeneration;
  Request.Path := FPath;
  Request.Component := AComponent;
  Request.PropertyName := APropertyName;
  Request.PropertyValue := APropertyValue;
  Request.ProfileKey := FActiveProfileKey;
  if TTyDesignerProtocol.IsStaleRequest(Request, FSessionId,
    FSessionGeneration, FLfmDocumentVersion, FDesignRevision,
    FFrameGeneration, Reason) then
  begin
    FLastRefusal := Reason;
    Exit(0);
  end;
  Result := Send(Request);
end;

procedure TTyDesignerClient.NoteLfmChanged(ANewVersion: Int64);
begin
  if ANewVersion > FLfmDocumentVersion then
    FLfmDocumentVersion := ANewVersion;
end;

function TTyDesignerClient.BuildProfile(const AKey,
  AHostPath: string): Boolean;
begin
  Result := False;
  if not TTyDesignerProtocol.ProfileKeyIsValid(AKey) then
  begin
    FLastRefusal := 'the profile key "' + AKey +
      '" is not a valid m19profile/v1 key and was refused.';
    Exit;
  end;
  if AHostPath = '' then
  begin
    FLastRefusal := 'the profile "' + AKey +
      '" names no host binary and was refused.';
    Exit;
  end;
  RememberProfile(AKey, AHostPath);
  Result := True;
end;

function TTyDesignerClient.SwitchProfile(const AKey: string): Boolean;
var
  Resolved: string;
begin
  Result := False;
  if not TTyDesignerProtocol.ProfileKeyIsValid(AKey) then
  begin
    FLastRefusal := 'the profile key "' + AKey +
      '" is not a valid m19profile/v1 key and was refused.';
    Exit;
  end;
  if AKey = FActiveProfileKey then
    Exit(True);
  FPreviousProfileKey := FActiveProfileKey;
  FActiveProfileKey := AKey;
  Resolved := HostPathFor(AKey);
  if Resolved <> '' then
    FHostPath := Resolved;
  if FStarted then
    RestartHost;
  Result := True;
end;

function TTyDesignerClient.RollbackProfile: Boolean;
var
  Resolved: string;
begin
  Result := False;
  if FPreviousProfileKey = '' then
  begin
    FLastRefusal := 'there is no previous profile to roll back to.';
    Exit;
  end;
  FActiveProfileKey := FPreviousProfileKey;
  FPreviousProfileKey := '';
  Resolved := HostPathFor(FActiveProfileKey);
  if Resolved <> '' then
    FHostPath := Resolved;
  if FStarted then
    RestartHost;
  Result := True;
end;

function TTyDesignerClient.ActivateGeneration(const ANewKey,
  ABaseKey: string; AHealthy: Boolean; out AReason: string): Boolean;
var
  Resolved: string;
begin
  Result := False;
  if not AHealthy then
  begin
    FLastRefusal := 'the generation "' + ANewKey +
      '" is not healthy and was refused.';
    AReason := FLastRefusal;
    Exit;
  end;
  if ABaseKey <> FActiveProfileKey then
  begin
    FLastRefusal := 'the base profile "' + ABaseKey +
      '" is stale and was refused.';
    AReason := FLastRefusal;
    Exit;
  end;
  if not TTyDesignerProtocol.ProfileKeyIsValid(ANewKey) then
  begin
    FLastRefusal := 'the profile key "' + ANewKey +
      '" is not a valid m19profile/v1 key and was refused.';
    AReason := FLastRefusal;
    Exit;
  end;
  if ANewKey = FActiveProfileKey then
  begin
    AReason := '';
    Exit(True);
  end;
  FPreviousProfileKey := FActiveProfileKey;
  FActiveProfileKey := ANewKey;
  Resolved := HostPathFor(ANewKey);
  if Resolved <> '' then
    FHostPath := Resolved;
  if FStarted then
    RestartHost;
  AReason := '';
  Result := True;
end;

end.
