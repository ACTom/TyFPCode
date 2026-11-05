unit tyfpcode.design.session;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.design.protocol;

type
  TTyDesignerSessionState = (dssClosed, dssProvisioning, dssLoading,
    dssReady, dssGesture, dssResynchronizing, dssDegraded, dssDisconnected,
    dssRestarting, dssFailed, dssUnresolved);

  TTyDesignerSession = class
  private
    FActiveGesture: string;
    FDesignRevision: Int64;
    FFrameGeneration: Int64;
    FGeneration: Int64;
    FHasPrepared: Boolean;
    FLastReason: string;
    FLastValidLfm: string;
    FLfmVersion: Int64;
    FMissingClass: string;
    FPreparedPayload: string;
    FPreview: string;
    FPreviewValid: Boolean;
    FProfileKey: string;
    FSessionId: string;
    FState: TTyDesignerSessionState;
  public
    constructor Create(const ASessionId: string);
    procedure Provision;
    procedure BeginLoad(ALfmVersion: Int64);
    procedure FinishLoad(ADesignRevision, AFrameGeneration: Int64;
      const APreview: string);
    procedure BeginGesture;
    procedure BeginNamedGesture(const AGestureId: string);
    procedure EndGesture(ADesignRevision, AFrameGeneration: Int64);
    procedure BeginResynchronize;
    procedure FinishResynchronize(ADesignRevision, AFrameGeneration: Int64;
      const APreview: string);
    procedure Degrade(const AReason: string);
    procedure NoteMissing(const AClassName, AReason: string);
    procedure ResolveMissing(ALfmVersion: Int64);
    procedure NotifyDisconnected;
    procedure Restart;
    procedure FinishRestart;
    procedure Fail(const AReason: string);
    procedure Close;
    function GenerationIsCurrent(AGeneration: Int64): Boolean;
    function HandleIsCurrent(AGeneration, ADesignRevision: Int64): Boolean;
    function TryAcceptFrame(ADesignRevision, AFrameGeneration: Int64;
      const APreview: string; out AReason: string): Boolean;
    function TryPrepare(ABaseLfmVersion: Int64; const APayload: string;
      out AReason: string): Boolean;
    function ApplyLfm(const ALfmText: string; ALfmVersion: Int64): Boolean;
    function OfferRequest(const ARequest: TTyDesignerRequest;
      out AReason: string): Boolean;
    function ReopenOnGeneration(const ANewProfileKey: string;
      ALfmVersion: Int64; out ACancelledGesture: string): Boolean;
    property ActiveGesture: string read FActiveGesture;
    property DesignRevision: Int64 read FDesignRevision;
    property FrameGeneration: Int64 read FFrameGeneration;
    property Generation: Int64 read FGeneration;
    property HasPrepared: Boolean read FHasPrepared;
    property LastReason: string read FLastReason;
    property LastValidLfm: string read FLastValidLfm;
    property LfmVersion: Int64 read FLfmVersion;
    property MissingClass: string read FMissingClass;
    property PreparedPayload: string read FPreparedPayload;
    property Preview: string read FPreview;
    property PreviewValid: Boolean read FPreviewValid;
    property ProfileKey: string read FProfileKey;
    property SessionId: string read FSessionId;
    property State: TTyDesignerSessionState read FState;
  end;

function DesignerSessionStateName(AState: TTyDesignerSessionState): string;
function DesignerLfmIsValid(const ALfmText: string): Boolean;

implementation

function DesignerSessionStateName(AState: TTyDesignerSessionState): string;
begin
  case AState of
    dssClosed: Result := 'Closed';
    dssProvisioning: Result := 'Provisioning';
    dssLoading: Result := 'Loading';
    dssReady: Result := 'Ready';
    dssGesture: Result := 'Gesture';
    dssResynchronizing: Result := 'Resynchronizing';
    dssDegraded: Result := 'Degraded';
    dssDisconnected: Result := 'Disconnected';
    dssRestarting: Result := 'Restarting';
    dssFailed: Result := 'Failed';
    dssUnresolved: Result := 'Unresolved';
  end;
end;

function DesignerLfmIsValid(const ALfmText: string): Boolean;
var
  Lowered: string;
begin
  Lowered := LowerCase(Trim(ALfmText));
  Result := (Copy(Lowered, 1, 7) = 'object ') and
    (Pos('end', Lowered) > 0);
end;

constructor TTyDesignerSession.Create(const ASessionId: string);
begin
  inherited Create;
  FSessionId := ASessionId;
  FGeneration := 1;
  FState := dssClosed;
end;

procedure TTyDesignerSession.Provision;
begin
  FState := dssProvisioning;
end;

procedure TTyDesignerSession.BeginLoad(ALfmVersion: Int64);
begin
  FLfmVersion := ALfmVersion;
  FState := dssLoading;
end;

procedure TTyDesignerSession.FinishLoad(ADesignRevision,
  AFrameGeneration: Int64; const APreview: string);
begin
  FDesignRevision := ADesignRevision;
  FFrameGeneration := AFrameGeneration;
  FPreview := APreview;
  FPreviewValid := True;
  FState := dssReady;
end;

procedure TTyDesignerSession.BeginGesture;
begin
  FActiveGesture := '';
  FState := dssGesture;
end;

procedure TTyDesignerSession.BeginNamedGesture(const AGestureId: string);
begin
  FActiveGesture := AGestureId;
  FState := dssGesture;
end;

procedure TTyDesignerSession.EndGesture(ADesignRevision,
  AFrameGeneration: Int64);
begin
  FActiveGesture := '';
  FDesignRevision := ADesignRevision;
  FFrameGeneration := AFrameGeneration;
  FState := dssReady;
end;

procedure TTyDesignerSession.BeginResynchronize;
begin
  FState := dssResynchronizing;
end;

procedure TTyDesignerSession.FinishResynchronize(ADesignRevision,
  AFrameGeneration: Int64; const APreview: string);
begin
  FDesignRevision := ADesignRevision;
  FFrameGeneration := AFrameGeneration;
  FPreview := APreview;
  FPreviewValid := True;
  FState := dssReady;
end;

procedure TTyDesignerSession.Degrade(const AReason: string);
begin
  FLastReason := AReason;
  FState := dssDegraded;
end;

procedure TTyDesignerSession.NoteMissing(const AClassName,
  AReason: string);
begin
  FMissingClass := AClassName;
  FLastReason := AReason;
  FState := dssUnresolved;
end;

procedure TTyDesignerSession.ResolveMissing(ALfmVersion: Int64);
begin
  FMissingClass := '';
  FLfmVersion := ALfmVersion;
  if FState = dssUnresolved then
    FState := dssLoading;
end;

function TTyDesignerSession.ReopenOnGeneration(const ANewProfileKey: string;
  ALfmVersion: Int64; out ACancelledGesture: string): Boolean;
begin
  ACancelledGesture := FActiveGesture;
  FActiveGesture := '';
  FHasPrepared := False;
  FPreparedPayload := '';
  FProfileKey := ANewProfileKey;
  FLfmVersion := ALfmVersion;
  FState := dssLoading;
  Result := True;
end;

procedure TTyDesignerSession.NotifyDisconnected;
begin
  FLastReason :=
    'the designer host disconnected and the session waits for a restart.';
  FState := dssDisconnected;
end;

procedure TTyDesignerSession.Restart;
begin
  Inc(FGeneration);
  FHasPrepared := False;
  FPreparedPayload := '';
  FLastReason := '';
  FState := dssRestarting;
end;

procedure TTyDesignerSession.FinishRestart;
begin
  FState := dssProvisioning;
end;

procedure TTyDesignerSession.Fail(const AReason: string);
begin
  FLastReason := AReason;
  FState := dssFailed;
end;

procedure TTyDesignerSession.Close;
begin
  FState := dssClosed;
end;

function TTyDesignerSession.GenerationIsCurrent(
  AGeneration: Int64): Boolean;
begin
  Result := AGeneration = FGeneration;
end;

function TTyDesignerSession.HandleIsCurrent(AGeneration,
  ADesignRevision: Int64): Boolean;
begin
  Result := (AGeneration = FGeneration) and
    (ADesignRevision = FDesignRevision);
end;

function TTyDesignerSession.TryAcceptFrame(ADesignRevision,
  AFrameGeneration: Int64; const APreview: string;
  out AReason: string): Boolean;
begin
  if not (FState in [dssReady, dssGesture, dssResynchronizing]) then
  begin
    AReason := 'the session is not ready and refuses the frame.';
    Exit(False);
  end;
  if ADesignRevision <> FDesignRevision then
  begin
    if ADesignRevision < FDesignRevision then
      AReason := 'stale DesignRevision ' + IntToStr(ADesignRevision) +
        ' is behind ' + IntToStr(FDesignRevision) + ' and was refused.'
    else
      AReason := 'mismatched DesignRevision ' + IntToStr(ADesignRevision) +
        ' does not match ' + IntToStr(FDesignRevision) +
        ' and was refused.';
    Exit(False);
  end;
  if AFrameGeneration < FFrameGeneration then
  begin
    AReason := 'stale FrameGeneration ' + IntToStr(AFrameGeneration) +
      ' is behind ' + IntToStr(FFrameGeneration) + ' and was refused.';
    Exit(False);
  end;
  FFrameGeneration := AFrameGeneration;
  FPreview := APreview;
  FPreviewValid := True;
  AReason := '';
  Result := True;
end;

function TTyDesignerSession.TryPrepare(ABaseLfmVersion: Int64;
  const APayload: string; out AReason: string): Boolean;
var
  StaleRequest: TTyDesignerRequest;
begin
  if not (FState in [dssReady, dssGesture]) then
  begin
    AReason := 'the session is not ready and refuses the prepare.';
    Exit(False);
  end;
  StaleRequest := Default(TTyDesignerRequest);
  StaleRequest.Verb := dsvPrepare;
  StaleRequest.SessionId := FSessionId;
  StaleRequest.SessionGeneration := FGeneration;
  StaleRequest.LfmDocumentVersion := ABaseLfmVersion;
  StaleRequest.DesignRevision := FDesignRevision;
  StaleRequest.FrameGeneration := FFrameGeneration;
  if DesignerRequestIsStale(StaleRequest, FSessionId, FGeneration,
    FLfmVersion, FDesignRevision, FFrameGeneration, AReason) then
  begin
    FHasPrepared := False;
    Exit(False);
  end;
  FPreparedPayload := APayload;
  FHasPrepared := True;
  AReason := '';
  Result := True;
end;

function TTyDesignerSession.ApplyLfm(const ALfmText: string;
  ALfmVersion: Int64): Boolean;
begin
  if not DesignerLfmIsValid(ALfmText) then
  begin
    FLastReason :=
      'the lfm text is invalid and the last valid preview is kept.';
    FState := dssDegraded;
    Exit(False);
  end;
  FLfmVersion := ALfmVersion;
  FLastValidLfm := ALfmText;
  if FState = dssDegraded then
    FState := dssResynchronizing;
  Result := True;
end;

function TTyDesignerSession.OfferRequest(const ARequest: TTyDesignerRequest;
  out AReason: string): Boolean;
begin
  Result := not TTyDesignerProtocol.IsStaleRequest(ARequest, FSessionId,
    FGeneration, FLfmVersion, FDesignRevision, FFrameGeneration, AReason);
end;

end.
