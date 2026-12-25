unit tyfpcode.lang.client;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.lang.context,
  tyfpcode.lang.protocol;

const
  LanguageWorkerBinaryName = 'tyfpcode-langworker.exe';
  LanguageClientNoWorker =
    'The Pascal language worker is not running.';

type
  TTyLangResponseEvent = procedure(Sender: TObject;
    AKind: TTyLangRequestKind;
    const AResponse: TTyLangResponse) of object;

  TTyPendingRequest = record
    Correlation: Int64;
    Kind: TTyLangRequestKind;
    Path: string;
    DocumentVersion: Int64;
    AskedAgain: Boolean;
    Line: string;
  end;

  TTyClientMirror = record
    Path: string;
    Version: Int64;
    Text: string;
  end;

  TTyLanguageClient = class
  private
    FBuffer: string;
    FContext: TTyAnalysisContext;
    FDroppedStale: Integer;
    FExited: Boolean;
    FMirrors: array of TTyClientMirror;
    FNextCorrelation: Int64;
    FOnResponse: TTyLangResponseEvent;
    FPending: array of TTyPendingRequest;
    FProcesses: ITyProcessFactory;
    FRestarts: Integer;
    FRunner: ITyProcessRunner;
    FStartFailureReason: string;
    FResendOnStart: Boolean;
    FStarted: Boolean;
    FSwitched: Boolean;
    FWorkerPath: string;
    function EnsureRunner: Boolean;
    function IndexOfMirror(const APath: string): Integer;
    function IndexOfPending(ACorrelation: Int64): Integer;
    function NextCorrelation: Int64;
    function Send(var ARequest: TTyLangRequest): Int64;
    function SpecForContext: TProcessSpec;
    procedure DispatchLine(const ALine: string);
    procedure DropPending;
    procedure KeepQuestions;
    procedure AskAgain;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure ResendMirrors;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AWorkerPath: string);
    destructor Destroy; override;
    function CurrentVersion(const APath: string): Int64;
    function HasMirror(const APath: string): Boolean;
    function IsRunning: Boolean;
    function AwaitsAnswer: Boolean;
    function Awaits(ACorrelation: Int64): Boolean;
    function MirrorCount: Integer;
    function OpenDocument(const APath: string; AVersion: Int64;
      const AText: string): Int64;
    function ChangeDocument(const APath: string; AVersion: Int64;
      const AText: string): Int64;
    function CloseDocument(const APath: string): Int64;
    function RequestAt(AKind: TTyLangRequestKind; const APath: string;
      ALine, AColumn: Integer; const APrefix, AScope: string): Int64;
    function RequestRename(const APath: string; ALine, AColumn: Integer;
      const ANewName, AScope: string): Int64;
    procedure Poll;
    procedure SetContext(const AContext: TTyAnalysisContext);
    procedure Stop;
    property DroppedStale: Integer read FDroppedStale;
    property OnResponse: TTyLangResponseEvent read FOnResponse
      write FOnResponse;
    property Restarts: Integer read FRestarts;
    property StartFailureReason: string read FStartFailureReason;
  end;

function LanguageWorkerScratchDirectory: string;

implementation

uses
  tyfpcode.core.paths;

const
  QuestionKinds = [lrkCompletion, lrkDefinition, lrkReferences, lrkRename,
    lrkSignature, lrkHover, lrkCompleteCode, lrkJump, lrkAddUnit];
  KeptKinds = QuestionKinds + [lrkDiagnostics, lrkUnits];

function LanguageWorkerScratchDirectory: string;
begin
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'tyfpcode-langworker';
end;

constructor TTyLanguageClient.Create(const AProcesses: ITyProcessFactory;
  const AWorkerPath: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FWorkerPath := AWorkerPath;
  FNextCorrelation := 0;
end;

destructor TTyLanguageClient.Destroy;
begin
  Stop;
  FRunner := nil;
  FProcesses := nil;
  inherited Destroy;
end;

procedure TTyLanguageClient.SetContext(const AContext: TTyAnalysisContext);
begin
  if FStarted and (FContext.Identity = AContext.Identity) then
    Exit;
  FContext := AContext;
  FSwitched := FSwitched or IsRunning;
  Stop;
  if FStarted then
    FResendOnStart := True;
  FStarted := False;
end;

function TTyLanguageClient.SpecForContext: TProcessSpec;

  procedure Add(const AValue: string);
  begin
    SetLength(Result.Arguments, Length(Result.Arguments) + 1);
    Result.Arguments[High(Result.Arguments)] := AValue;
  end;

begin
  Result.Executable := FWorkerPath;
  SetLength(Result.Arguments, 0);
  Add('--project=' + FContext.ProjectPath);
  Add('--root=' + FContext.ProjectRoot);
  Add('--compiler=' + FContext.CompilerPath);
  Add('--compiler-version=' + FContext.CompilerVersion);
  Add('--cpu=' + FContext.TargetCpu);
  Add('--os=' + FContext.TargetOs);
  Add('--build-mode=' + FContext.BuildMode);
  Add('--unit-paths=' + FContext.UnitPaths);
  Add('--include-paths=' + FContext.IncludePaths);
  Add('--defines=' + FContext.Defines);
  Add('--source-directories=' + FContext.SourceDirectories);
  Add('--fpc-source=' + FContext.FpcSourceDirectory);
  Add('--lazarus=' + FContext.LazarusDirectory);
  Result.WorkingDirectory := LanguageWorkerScratchDirectory;
  ForceDirectories(Result.WorkingDirectory);
  Result.MaxBufferedBytes := ProcessPassesOutput;
  Result.KeepInputOpen := True;
end;

procedure TTyLanguageClient.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AIsStdErr then
    Exit;
  FBuffer := FBuffer + string(AText);
end;

procedure TTyLanguageClient.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
end;

function TTyLanguageClient.EnsureRunner: Boolean;
var
  Index: Integer;
  Reason: string;
begin
  Result := False;
  if not FContext.IsComplete(Reason) then
    Exit;
  if Assigned(FRunner) and not FExited and FRunner.IsRunning then
    Exit(True);

  if FStarted then
    Inc(FRestarts);
  KeepQuestions;
  FBuffer := '';
  FExited := False;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(SpecForContext);
  except
    on E: Exception do
    begin
      FStartFailureReason := E.Message;
      FRunner := nil;
      FExited := True;
      DropPending;
      Exit(False);
    end;
  end;
  FStartFailureReason := '';
  if FStarted or FResendOnStart then
    ResendMirrors;
  for Index := 0 to High(FPending) do
  begin
    FRunner.WriteLine(FPending[Index].Line);
    FPending[Index].AskedAgain := not FSwitched;
  end;
  FResendOnStart := False;
  FSwitched := False;
  FStarted := True;
  Result := True;
end;

function TTyLanguageClient.IsRunning: Boolean;
begin
  Result := Assigned(FRunner) and not FExited and FRunner.IsRunning;
end;

function TTyLanguageClient.NextCorrelation: Int64;
begin
  Inc(FNextCorrelation);
  Result := FNextCorrelation;
end;

function TTyLanguageClient.IndexOfMirror(const APath: string): Integer;
var
  Index: Integer;
  Wanted: string;
begin
  Wanted := ExpandedPath(APath);
  for Index := 0 to High(FMirrors) do
    if SameExpandedPath(FMirrors[Index].Path, Wanted) then
      Exit(Index);
  Result := -1;
end;

function TTyLanguageClient.AwaitsAnswer: Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FPending) do
    if FPending[Index].Kind in QuestionKinds then
      Exit(True);
  Result := False;
end;

function TTyLanguageClient.Awaits(ACorrelation: Int64): Boolean;
begin
  Result := IndexOfPending(ACorrelation) >= 0;
end;

function TTyLanguageClient.IndexOfPending(ACorrelation: Int64): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FPending) do
    if FPending[Index].Correlation = ACorrelation then
      Exit(Index);
  Result := -1;
end;

function TTyLanguageClient.CurrentVersion(const APath: string): Int64;
var
  Index: Integer;
begin
  Index := IndexOfMirror(APath);
  if Index < 0 then
    Exit(0);
  Result := FMirrors[Index].Version;
end;

function TTyLanguageClient.HasMirror(const APath: string): Boolean;
begin
  Result := IndexOfMirror(APath) >= 0;
end;

function TTyLanguageClient.MirrorCount: Integer;
begin
  Result := Length(FMirrors);
end;

procedure TTyLanguageClient.DropPending;
begin
  SetLength(FPending, 0);
end;

procedure TTyLanguageClient.KeepQuestions;
var
  Index, Kept: Integer;
begin
  Kept := 0;
  for Index := 0 to High(FPending) do
    if not FPending[Index].AskedAgain and
      (FPending[Index].Kind in KeptKinds) and
      HasMirror(FPending[Index].Path) and
      (FPending[Index].DocumentVersion =
      CurrentVersion(FPending[Index].Path)) then
    begin
      FPending[Kept] := FPending[Index];
      Inc(Kept);
    end;
  SetLength(FPending, Kept);
end;

procedure TTyLanguageClient.AskAgain;
begin
  if (Length(FPending) = 0) or IsRunning then
    Exit;
  KeepQuestions;
  if (Length(FPending) = 0) or not EnsureRunner then
    DropPending;
end;

function TTyLanguageClient.Send(var ARequest: TTyLangRequest): Int64;
begin
  Result := 0;
  if not EnsureRunner then
    Exit;
  ARequest.Correlation := NextCorrelation;
  SetLength(FPending, Length(FPending) + 1);
  FPending[High(FPending)].Correlation := ARequest.Correlation;
  FPending[High(FPending)].Kind := ARequest.Kind;
  FPending[High(FPending)].Path := ARequest.Path;
  FPending[High(FPending)].DocumentVersion := ARequest.DocumentVersion;
  FPending[High(FPending)].AskedAgain := False;
  FPending[High(FPending)].Line := '';
  if ARequest.Kind in KeptKinds then
    FPending[High(FPending)].Line := ARequest.Encode;
  FRunner.WriteLine(ARequest.Encode);
  Result := ARequest.Correlation;
end;

procedure TTyLanguageClient.ResendMirrors;
var
  Index: Integer;
  Request: TTyLangRequest;
begin
  for Index := 0 to High(FMirrors) do
  begin
    FillChar(Request, SizeOf(Request), 0);
    Request.Path := '';
    Request.Prefix := '';
    Request.Text := '';
    Request.Scope := '';
    Request.Kind := lrkOpen;
    Request.Correlation := NextCorrelation;
    Request.Path := FMirrors[Index].Path;
    Request.DocumentVersion := FMirrors[Index].Version;
    Request.Text := FMirrors[Index].Text;
    FRunner.WriteLine(Request.Encode);
  end;
end;

function TTyLanguageClient.OpenDocument(const APath: string;
  AVersion: Int64; const AText: string): Int64;
var
  Index: Integer;
  Request: TTyLangRequest;
begin
  Index := IndexOfMirror(APath);
  if Index < 0 then
  begin
    SetLength(FMirrors, Length(FMirrors) + 1);
    Index := High(FMirrors);
    FMirrors[Index].Path := ExpandFileName(APath);
  end;
  FMirrors[Index].Version := AVersion;
  FMirrors[Index].Text := AText;

  FillChar(Request, SizeOf(Request), 0);
  Request.Path := '';
  Request.Prefix := '';
  Request.Text := '';
  Request.Scope := '';
  Request.Kind := lrkOpen;
  Request.Path := FMirrors[Index].Path;
  Request.DocumentVersion := AVersion;
  Request.Text := AText;
  Result := Send(Request);
end;

function TTyLanguageClient.ChangeDocument(const APath: string;
  AVersion: Int64; const AText: string): Int64;
var
  Index: Integer;
  Request: TTyLangRequest;
begin
  Index := IndexOfMirror(APath);
  if Index < 0 then
    Exit(OpenDocument(APath, AVersion, AText));
  FMirrors[Index].Version := AVersion;
  FMirrors[Index].Text := AText;

  FillChar(Request, SizeOf(Request), 0);
  Request.Path := '';
  Request.Prefix := '';
  Request.Text := '';
  Request.Scope := '';
  Request.Kind := lrkChange;
  Request.Path := FMirrors[Index].Path;
  Request.DocumentVersion := AVersion;
  Request.Text := AText;
  Result := Send(Request);
end;

function TTyLanguageClient.CloseDocument(const APath: string): Int64;
var
  Index, Shift: Integer;
  Request: TTyLangRequest;
  Resolved: string;
begin
  Index := IndexOfMirror(APath);
  if Index < 0 then
    Exit(0);
  Resolved := FMirrors[Index].Path;
  for Shift := Index to High(FMirrors) - 1 do
    FMirrors[Shift] := FMirrors[Shift + 1];
  SetLength(FMirrors, Length(FMirrors) - 1);

  FillChar(Request, SizeOf(Request), 0);
  Request.Path := '';
  Request.Prefix := '';
  Request.Text := '';
  Request.Scope := '';
  Request.Kind := lrkClose;
  Request.Path := Resolved;
  Result := Send(Request);
end;

function TTyLanguageClient.RequestAt(AKind: TTyLangRequestKind;
  const APath: string; ALine, AColumn: Integer;
  const APrefix, AScope: string): Int64;
var
  Request: TTyLangRequest;
begin
  FillChar(Request, SizeOf(Request), 0);
  Request.Path := '';
  Request.Prefix := '';
  Request.Text := '';
  Request.Scope := '';
  Request.Kind := AKind;
  Request.Path := ExpandFileName(APath);
  Request.DocumentVersion := CurrentVersion(APath);
  Request.Line := ALine;
  Request.Column := AColumn;
  Request.Prefix := APrefix;
  Request.Scope := AScope;
  Result := Send(Request);
end;

function TTyLanguageClient.RequestRename(const APath: string;
  ALine, AColumn: Integer; const ANewName, AScope: string): Int64;
var
  Request: TTyLangRequest;
begin
  FillChar(Request, SizeOf(Request), 0);
  Request.Path := '';
  Request.Prefix := '';
  Request.Text := '';
  Request.Scope := '';
  Request.NewName := '';
  Request.Kind := lrkRename;
  Request.Path := ExpandFileName(APath);
  Request.DocumentVersion := CurrentVersion(APath);
  Request.Line := ALine;
  Request.Column := AColumn;
  Request.NewName := ANewName;
  Request.Scope := AScope;
  Result := Send(Request);
end;

procedure TTyLanguageClient.DispatchLine(const ALine: string);
var
  Index: Integer;
  Pending: TTyPendingRequest;
  Reason: string;
  Response: TTyLangResponse;
begin
  if not DecodeResponse(ALine, Response, Reason) then
    Exit;
  Index := IndexOfPending(Response.Correlation);
  if Index < 0 then
    Exit;
  Pending := FPending[Index];
  for Index := IndexOfPending(Response.Correlation) to High(FPending) - 1 do
    FPending[Index] := FPending[Index + 1];
  SetLength(FPending, Length(FPending) - 1);

  if (Pending.Path <> '') and (Pending.Kind <> lrkCompletion) and
    (Pending.DocumentVersion <> CurrentVersion(Pending.Path)) then
  begin
    Inc(FDroppedStale);
    Exit;
  end;
  if Assigned(FOnResponse) then
    FOnResponse(Self, Pending.Kind, Response);
end;

procedure TTyLanguageClient.Poll;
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
  AskAgain;
end;

procedure TTyLanguageClient.Stop;
begin
  if Assigned(FRunner) and FRunner.IsRunning then
    FRunner.RequestStop;
  FRunner := nil;
  FExited := True;
end;

end.
