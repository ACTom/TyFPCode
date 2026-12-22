unit tyfpcode.design.client;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.design.protocol;

type
  TTyDesignerAnswerEvent = procedure(Sender: TObject;
    const ARequest: TTyDesignerRequest;
    const AResponse: TTyDesignerResponse) of object;

  TTyDesignerClient = class
  private
    FBuffer: string;
    FDesignRevision: Int64;
    FExited: Boolean;
    FExitCode: Integer;
    FFailure: string;
    FHostPath: string;
    FLazarusFolder: string;
    FLfmVersion: Int64;
    FNextCorrelation: Int64;
    FOnAnswer: TTyDesignerAnswerEvent;
    FOnLost: TNotifyEvent;
    FOnRequest: TNotifyEvent;
    FPending: array of TTyDesignerRequest;
    FProcesses: ITyProcessFactory;
    FRunner: ITyProcessRunner;
    FSafeMode: Boolean;
    FSessionGeneration: Int64;
    FSessionId: string;
    FStarts: Integer;
    function SpecForHost: TProcessSpec;
    procedure DispatchLine(const ALine: string);
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure NoteFailure(const AMessage: string);
    procedure NoteLost;
    procedure StartHost;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AHostPath, ASessionId: string);
    destructor Destroy; override;
    function IsRunning: Boolean;
    function HostProcessId: LongWord;
    function PendingCount: Integer;
    function Send(ARequest: TTyDesignerRequest): Int64;
    procedure Poll;
    procedure Stop;
    procedure WarmHost;
    property DesignRevision: Int64 read FDesignRevision;
    property ExitCode: Integer read FExitCode;
    property Failure: string read FFailure;
    property HostPath: string read FHostPath write FHostPath;
    property LazarusFolder: string read FLazarusFolder write FLazarusFolder;
    property LfmVersion: Int64 read FLfmVersion write FLfmVersion;
    property OnAnswer: TTyDesignerAnswerEvent read FOnAnswer write FOnAnswer;
    property OnLost: TNotifyEvent read FOnLost write FOnLost;
    property OnRequest: TNotifyEvent read FOnRequest write FOnRequest;
    property SafeMode: Boolean read FSafeMode write FSafeMode;
    property SessionGeneration: Int64 read FSessionGeneration;
    property SessionId: string read FSessionId;
    property Starts: Integer read FStarts;
  end;

implementation

uses
  StrUtils;

constructor TTyDesignerClient.Create(const AProcesses: ITyProcessFactory;
  const AHostPath, ASessionId: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FHostPath := AHostPath;
  FSessionId := ASessionId;
  if FSessionId = '' then
    FSessionId := 'designer-' + IntToStr(GetTickCount64);
end;

destructor TTyDesignerClient.Destroy;
begin
  FOnLost := nil;
  FOnAnswer := nil;
  Stop;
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
  Result.Executable := FHostPath;
  SetLength(Result.Arguments, 0);
  Add('--session=' + FSessionId);
  Add('--generation=' + IntToStr(FSessionGeneration));
  if FSafeMode then
    Add('--safe');
  if FLazarusFolder <> '' then
    Add('--lazarus=' + FLazarusFolder);
  Result.WorkingDirectory := '';
  Result.MaxBufferedBytes := ProcessPassesOutput;
  Result.KeepInputOpen := True;
end;

procedure TTyDesignerClient.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if not AIsStdErr then
    FBuffer := FBuffer + string(AText);
end;

procedure TTyDesignerClient.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
  FExitCode := AExitCode;
end;

procedure TTyDesignerClient.StartHost;
begin
  if Assigned(FRunner) then
    Exit;
  SetLength(FPending, 0);
  FBuffer := '';
  FExited := False;
  FExitCode := 0;
  FFailure := '';
  FDesignRevision := 0;
  Inc(FSessionGeneration);
  Inc(FStarts);
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(SpecForHost);
  except
    on E: Exception do
      NoteFailure(E.Message);
  end;
end;

procedure TTyDesignerClient.NoteFailure(const AMessage: string);
begin
  FFailure := AMessage;
  FExited := True;
end;

function TTyDesignerClient.IsRunning: Boolean;
begin
  Result := Assigned(FRunner) and not FExited and FRunner.IsRunning;
end;

function TTyDesignerClient.HostProcessId: LongWord;
begin
  Result := 0;
  if IsRunning then
    Result := FRunner.OwnedProcessId;
end;

function TTyDesignerClient.PendingCount: Integer;
begin
  Result := Length(FPending);
end;

function TTyDesignerClient.Send(ARequest: TTyDesignerRequest): Int64;
begin
  StartHost;
  Inc(FNextCorrelation);
  ARequest.Correlation := FNextCorrelation;
  ARequest.SessionId := FSessionId;
  ARequest.SessionGeneration := FSessionGeneration;
  ARequest.LfmDocumentVersion := FLfmVersion;
  ARequest.DesignRevision := FDesignRevision;
  SetLength(FPending, Length(FPending) + 1);
  FPending[High(FPending)] := ARequest;
  if not FExited then
    FRunner.WriteLine(ARequest.Encode);
  Result := ARequest.Correlation;
  if Assigned(FOnRequest) then
    FOnRequest(Self);
end;

procedure TTyDesignerClient.DispatchLine(const ALine: string);
var
  Index, Place: Integer;
  Reason: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
begin
  if not DecodeDesignerResponse(ALine, Response, Reason) or
    (Response.SessionGeneration <> FSessionGeneration) then
    Exit;
  Request := Default(TTyDesignerRequest);
  if Response.Correlation <> 0 then
  begin
    Place := -1;
    for Index := 0 to High(FPending) do
      if FPending[Index].Correlation = Response.Correlation then
        Place := Index;
    if Place < 0 then
      Exit;
    Request := FPending[Place];
    for Index := Place to High(FPending) - 1 do
      FPending[Index] := FPending[Index + 1];
    SetLength(FPending, Length(FPending) - 1);
  end
  else if Response.Verb = dsvFrame then
    Request.Verb := dsvFrame
  else if Response.Verb <> dsvNotice then
    Exit;
  if Response.DesignRevision > FDesignRevision then
    FDesignRevision := Response.DesignRevision;
  if Assigned(FOnAnswer) then
    FOnAnswer(Self, Request, Response);
end;

procedure TTyDesignerClient.NoteLost;
begin
  SetLength(FPending, 0);
  FRunner := nil;
  if Assigned(FOnLost) then
    FOnLost(Self);
end;

procedure TTyDesignerClient.Poll;
var
  Cut, Start: SizeInt;
  Lines: string;
begin
  if not Assigned(FRunner) then
    Exit;
  if not FExited then
    try
      FRunner.Poll;
    except
      on E: Exception do
        NoteFailure(E.Message);
    end;
  Cut := RPos(DesignerProtocolLineTerminator, FBuffer);
  if Cut > 0 then
  begin
    Lines := Copy(FBuffer, 1, Cut);
    Delete(FBuffer, 1, Cut);
    Start := 1;
    while Start <= Length(Lines) do
    begin
      Cut := Pos(DesignerProtocolLineTerminator, Lines, Start);
      DispatchLine(Trim(Copy(Lines, Start, Cut - Start)));
      Start := Cut + 1;
    end;
  end;
  if FExited then
    NoteLost;
end;

procedure TTyDesignerClient.Stop;
begin
  if Assigned(FRunner) and FRunner.IsRunning then
    FRunner.RequestStop;
  FRunner := nil;
  FExited := True;
  SetLength(FPending, 0);
end;

procedure TTyDesignerClient.WarmHost;
begin
  StartHost;
end;

end.
