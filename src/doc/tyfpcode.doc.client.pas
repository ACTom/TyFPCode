unit tyfpcode.doc.client;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.doc.sources,
  tyfpcode.doc.protocol;

const
  DocWorkerBinaryName = 'tyfpcode-docworker.exe';

type
  TTyDocResponseEvent = procedure(Sender: TObject;
    AKind: TTyDocRequestKind;
    const AResponse: TTyDocResponse) of object;

  TTyPendingDocRequest = record
    Correlation: Int64;
    Kind: TTyDocRequestKind;
    WantedGeneration: Int64;
  end;

  TTyDocIndexedSource = record
    Source: TTyDocSource;
    Content: string;
  end;

  TTyDocClient = class
  private
    FActiveGeneration: Int64;
    FActiveHash: string;
    FBuffer: string;
    FDroppedStale: Integer;
    FExited: Boolean;
    FNextCorrelation: Int64;
    FOnResponse: TTyDocResponseEvent;
    FPending: array of TTyPendingDocRequest;
    FProcesses: ITyProcessFactory;
    FRestarts: Integer;
    FRunner: ITyProcessRunner;
    FSources: array of TTyDocIndexedSource;
    FStarted: Boolean;
    FWorkerPath: string;
    function EnsureRunner: Boolean;
    function IndexOfPending(ACorrelation: Int64): Integer;
    function IndexOfSource(const ASourceId: string): Integer;
    function NextCorrelation: Int64;
    function Send(var ARequest: TTyDocRequest): Int64;
    function SpecForWorker: TProcessSpec;
    procedure DispatchLine(const ALine: string);
    procedure DropPending;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure ResendSources;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AWorkerPath: string);
    destructor Destroy; override;
    function IndexSource(const ASource: TTyDocSource;
      const AContent: string): Int64;
    function Lookup(const ASymbol, AWantedVersion: string): Int64;
    function Search(const AQuery: string): Int64;
    function IsRunning: Boolean;
    function SourceCount: Integer;
    function IndexedSource(AIndex: Integer): TTyDocSource;
    procedure Poll;
    procedure Stop;
    property ActiveGeneration: Int64 read FActiveGeneration;
    property ActiveHash: string read FActiveHash;
    property DroppedStale: Integer read FDroppedStale;
    property OnResponse: TTyDocResponseEvent read FOnResponse
      write FOnResponse;
    property Restarts: Integer read FRestarts;
  end;

implementation

constructor TTyDocClient.Create(const AProcesses: ITyProcessFactory;
  const AWorkerPath: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FWorkerPath := AWorkerPath;
  FNextCorrelation := 0;
end;

destructor TTyDocClient.Destroy;
begin
  Stop;
  FRunner := nil;
  FProcesses := nil;
  inherited Destroy;
end;

function TTyDocClient.SpecForWorker: TProcessSpec;
begin
  Result.Executable := FWorkerPath;
  SetLength(Result.Arguments, 0);
  SetLength(Result.Environment, 0);
  Result.WorkingDirectory := '';
  Result.MaxBufferedBytes := ProcessPassesOutput;
  Result.KeepInputOpen := True;
end;

procedure TTyDocClient.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AIsStdErr then
    Exit;
  FBuffer := FBuffer + string(AText);
end;

procedure TTyDocClient.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
end;

function TTyDocClient.EnsureRunner: Boolean;
begin
  Result := True;
  if Assigned(FRunner) and not FExited and FRunner.IsRunning then
    Exit;

  if FStarted then
    Inc(FRestarts);
  DropPending;
  FActiveGeneration := 0;
  FActiveHash := '';
  FBuffer := '';
  FExited := False;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  FRunner.Start(SpecForWorker);
  if FStarted then
    ResendSources;
  FStarted := True;
end;

function TTyDocClient.IsRunning: Boolean;
begin
  Result := Assigned(FRunner) and not FExited and FRunner.IsRunning;
end;

function TTyDocClient.NextCorrelation: Int64;
begin
  Inc(FNextCorrelation);
  Result := FNextCorrelation;
end;

function TTyDocClient.IndexOfPending(ACorrelation: Int64): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FPending) do
    if FPending[Index].Correlation = ACorrelation then
      Exit(Index);
  Result := -1;
end;

function TTyDocClient.IndexOfSource(const ASourceId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FSources) do
    if SameText(FSources[Index].Source.SourceId, ASourceId) then
      Exit(Index);
  Result := -1;
end;

function TTyDocClient.SourceCount: Integer;
begin
  Result := Length(FSources);
end;

function TTyDocClient.IndexedSource(AIndex: Integer): TTyDocSource;
begin
  if (AIndex < 0) or (AIndex >= Length(FSources)) then
    Exit(Default(TTyDocSource));
  Result := FSources[AIndex].Source;
end;

procedure TTyDocClient.DropPending;
begin
  SetLength(FPending, 0);
end;

function TTyDocClient.Send(var ARequest: TTyDocRequest): Int64;
begin
  Result := 0;
  if not EnsureRunner then
    Exit;
  ARequest.Correlation := NextCorrelation;
  SetLength(FPending, Length(FPending) + 1);
  FPending[High(FPending)].Correlation := ARequest.Correlation;
  FPending[High(FPending)].Kind := ARequest.Kind;
  FPending[High(FPending)].WantedGeneration := ARequest.Generation;
  FRunner.WriteLine(ARequest.Encode);
  Result := ARequest.Correlation;
end;

procedure TTyDocClient.ResendSources;
var
  Index: Integer;
  Request: TTyDocRequest;
begin
  for Index := 0 to High(FSources) do
  begin
    Request := Default(TTyDocRequest);
    Request.Kind := drkIndex;
    Request.SourceId := FSources[Index].Source.SourceId;
    Request.Origin := FSources[Index].Source.Origin;
    Request.Version := FSources[Index].Source.Version;
    Request.Tier := TierName(FSources[Index].Source.Tier);
    Request.Format := FormatName(FSources[Index].Source.Format);
    Request.Generation := FActiveGeneration;
    Request.Content := FSources[Index].Content;
    Send(Request);
  end;
end;

function TTyDocClient.IndexSource(const ASource: TTyDocSource;
  const AContent: string): Int64;
var
  Request: TTyDocRequest;
  Slot: Integer;
begin
  Slot := IndexOfSource(ASource.SourceId);
  if Slot < 0 then
  begin
    Slot := Length(FSources);
    SetLength(FSources, Slot + 1);
  end;
  FSources[Slot].Source := ASource;
  FSources[Slot].Content := AContent;

  Request := Default(TTyDocRequest);
  Request.Kind := drkIndex;
  Request.SourceId := ASource.SourceId;
  Request.Origin := ASource.Origin;
  Request.Version := ASource.Version;
  Request.Tier := TierName(ASource.Tier);
  Request.Format := FormatName(ASource.Format);
  Request.Generation := FActiveGeneration;
  Request.Content := AContent;
  Result := Send(Request);
end;

function TTyDocClient.Lookup(const ASymbol, AWantedVersion: string): Int64;
var
  Request: TTyDocRequest;
begin
  Request := Default(TTyDocRequest);
  Request.Kind := drkLookup;
  Request.SymbolName := ASymbol;
  Request.WantedVersion := AWantedVersion;
  Request.Generation := FActiveGeneration;
  Result := Send(Request);
end;

function TTyDocClient.Search(const AQuery: string): Int64;
var
  Request: TTyDocRequest;
begin
  Request := Default(TTyDocRequest);
  Request.Kind := drkSearch;
  Request.Query := AQuery;
  Request.Generation := FActiveGeneration;
  Result := Send(Request);
end;

procedure TTyDocClient.DispatchLine(const ALine: string);
var
  Index: Integer;
  Pending: TTyPendingDocRequest;
  Reason: string;
  Response: TTyDocResponse;
begin
  if not DecodeDocResponse(ALine, Response, Reason) then
    Exit;
  Index := IndexOfPending(Response.Correlation);
  if Index < 0 then
    Exit;
  Pending := FPending[Index];
  for Index := IndexOfPending(Response.Correlation) to High(FPending) - 1 do
    FPending[Index] := FPending[Index + 1];
  SetLength(FPending, Length(FPending) - 1);

  if (Response.Generation < Pending.WantedGeneration) or
    (Response.Generation < FActiveGeneration) then
  begin
    Inc(FDroppedStale);
    Exit;
  end;
  if (Pending.Kind = drkIndex) and (Response.Outcome = doOk) and
    (Response.Generation > FActiveGeneration) and
    (Response.ContentHash <> '') then
  begin
    FActiveGeneration := Response.Generation;
    FActiveHash := Response.ContentHash;
  end;
  if Assigned(FOnResponse) then
    FOnResponse(Self, Pending.Kind, Response);
end;

procedure TTyDocClient.Poll;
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
end;

procedure TTyDocClient.Stop;
begin
  if Assigned(FRunner) and FRunner.IsRunning then
    FRunner.RequestStop;
  FRunner := nil;
  FExited := True;
end;

end.
