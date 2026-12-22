unit tyfpcode.test.adapter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.test.catalog;

type
  TTyTestAdapterCapability = (tacList, tacRun, tacFilter, tacDebug,
    tacCoverage);

  TTyTestAdapterCapabilities = set of TTyTestAdapterCapability;

  TTyTestAdapter = class
  private
    FAdapterPath: string;
    FBuffer: string;
    FCapabilities: TTyTestAdapterCapabilities;
    FCompletedNames: array of string;
    FCompletedStates: array of string;
    FCrashed: Boolean;
    FCurrentFilter: string;
    FExitCode: Integer;
    FExited: Boolean;
    FLastReason: string;
    FListed: array of string;
    FNextCorrelation: Int64;
    FProcesses: ITyProcessFactory;
    FRunner: ITyProcessRunner;
    procedure AppendListed(const AName: string);
    procedure AppendCompleted(const AName, AState: string);
    procedure DispatchLine(const ALine: string);
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure ParseListPayload(const APayload: string);
    procedure ParseResultPayload(const APayload: string);
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AAdapterPath: string);
    function Start: Boolean;
    procedure SetCapabilities(ACapabilities: TTyTestAdapterCapabilities);
    function RequestList(out AReason: string): Int64;
    function RequestRun(const AFilter: string; out AReason: string): Int64;
    procedure Cancel;
    procedure Poll;
    procedure ImportList(ACatalog: TTyTestCatalog; const AProject,
      AContainer, AContext: string);
    function ListedCount: Integer;
    function ListedName(AIndex: Integer): string;
    function CompletedCount: Integer;
    function CompletedName(AIndex: Integer): string;
    function CompletedState(AIndex: Integer): string;
    property Crashed: Boolean read FCrashed;
    property LastReason: string read FLastReason;
  end;

function TestAdapterCapabilityName(
  ACapability: TTyTestAdapterCapability): string;

implementation

function TestAdapterCapabilityName(
  ACapability: TTyTestAdapterCapability): string;
begin
  case ACapability of
    tacList: Result := 'list';
    tacRun: Result := 'run';
    tacFilter: Result := 'filter';
    tacDebug: Result := 'debug';
    tacCoverage: Result := 'coverage';
  end;
end;

constructor TTyTestAdapter.Create(const AProcesses: ITyProcessFactory;
  const AAdapterPath: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FAdapterPath := AAdapterPath;
end;

function TTyTestAdapter.Start: Boolean;
var
  Spec: TProcessSpec;
begin
  FBuffer := '';
  FCurrentFilter := '';
  FCrashed := False;
  FExited := False;
  FExitCode := 0;
  FLastReason := '';
  SetLength(FListed, 0);
  SetLength(FCompletedNames, 0);
  SetLength(FCompletedStates, 0);
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  Spec.Executable := FAdapterPath;
  SetLength(Spec.Arguments, 0);
  Spec.WorkingDirectory := '';
  Spec.MaxBufferedBytes := ProcessPassesOutput;
  Spec.KeepInputOpen := True;
  SetLength(Spec.Environment, 0);
  FRunner.Start(Spec);
  Result := True;
end;

procedure TTyTestAdapter.SetCapabilities(
  ACapabilities: TTyTestAdapterCapabilities);
begin
  FCapabilities := ACapabilities;
end;

function TTyTestAdapter.RequestList(out AReason: string): Int64;
begin
  if not (tacList in FCapabilities) then
  begin
    AReason :=
      'list is not supported by this adapter ' +
      'and the request was refused before send.';
    Exit(0);
  end;
  Inc(FNextCorrelation);
  Result := FNextCorrelation;
  FRunner.WriteLine('LIST');
  AReason := '';
end;

function TTyTestAdapter.RequestRun(const AFilter: string;
  out AReason: string): Int64;
begin
  if not (tacRun in FCapabilities) then
  begin
    AReason :=
      'run is not supported by this adapter ' +
      'and the request was refused before send.';
    Exit(0);
  end;
  if (AFilter <> '') and not (tacFilter in FCapabilities) then
  begin
    AReason :=
      'filter is not supported by this adapter ' +
      'and the request was refused before send.';
    Exit(0);
  end;
  Inc(FNextCorrelation);
  Result := FNextCorrelation;
  FCurrentFilter := AFilter;
  if AFilter = '' then
    FRunner.WriteLine('RUN')
  else
    FRunner.WriteLine('RUN ' + AFilter);
  AReason := '';
end;

procedure TTyTestAdapter.Cancel;
begin
  if Assigned(FRunner) then
    FRunner.RequestStop;
end;

procedure TTyTestAdapter.AppendListed(const AName: string);
var
  Slot: Integer;
begin
  Slot := Length(FListed);
  SetLength(FListed, Slot + 1);
  FListed[Slot] := AName;
end;

procedure TTyTestAdapter.AppendCompleted(const AName, AState: string);
var
  Slot: Integer;
begin
  Slot := Length(FCompletedNames);
  SetLength(FCompletedNames, Slot + 1);
  SetLength(FCompletedStates, Slot + 1);
  FCompletedNames[Slot] := AName;
  FCompletedStates[Slot] := AState;
end;

procedure TTyTestAdapter.ParseListPayload(const APayload: string);
var
  CloseAt: Integer;
  Name: string;
  Rest: string;
begin
  SetLength(FListed, 0);
  Rest := APayload;
  while True do
  begin
    CloseAt := Pos('name="', Rest);
    if CloseAt = 0 then
      Exit;
    Delete(Rest, 1, CloseAt + Length('name="') - 1);
    CloseAt := Pos('"', Rest);
    if CloseAt = 0 then
      Exit;
    Name := Copy(Rest, 1, CloseAt - 1);
    Delete(Rest, 1, CloseAt);
    if Name <> '' then
      AppendListed(Name);
  end;
end;

procedure TTyTestAdapter.ParseResultPayload(const APayload: string);
var
  Split: Integer;
  Name, State: string;
begin
  Split := Pos('=', APayload);
  if Split = 0 then
    Exit;
  Name := Trim(Copy(APayload, 1, Split - 1));
  State := Trim(Copy(APayload, Split + 1, Length(APayload) - Split));
  if Name = '' then
    Exit;
  if (FCurrentFilter <> '') and (Name <> FCurrentFilter) then
    Exit;
  AppendCompleted(Name, State);
end;

procedure TTyTestAdapter.DispatchLine(const ALine: string);
begin
  if Copy(ALine, 1, Length('LIST ')) = 'LIST ' then
    ParseListPayload(Copy(ALine, Length('LIST ') + 1, Length(ALine)))
  else if Copy(ALine, 1, Length('RESULT ')) = 'RESULT ' then
    ParseResultPayload(Copy(ALine, Length('RESULT ') + 1, Length(ALine)));
end;

procedure TTyTestAdapter.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AIsStdErr then
    Exit;
  FBuffer := FBuffer + string(AText);
end;

procedure TTyTestAdapter.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
  FExitCode := AExitCode;
  FCrashed := True;
  FLastReason :=
    'the test adapter exited with code ' + IntToStr(FExitCode) +
    ' and completed results were kept.';
end;

procedure TTyTestAdapter.Poll;
var
  Cut: Integer;
  Line: string;
begin
  if Assigned(FRunner) then
    FRunner.Poll;
  while True do
  begin
    Cut := Pos(#10, FBuffer);
    if Cut = 0 then
      Exit;
    Line := Copy(FBuffer, 1, Cut - 1);
    Delete(FBuffer, 1, Cut);
    Line := StringReplace(Line, #13, '', [rfReplaceAll]);
    if Trim(Line) = '' then
      Continue;
    DispatchLine(Trim(Line));
  end;
end;

procedure TTyTestAdapter.ImportList(ACatalog: TTyTestCatalog;
  const AProject, AContainer, AContext: string);
var
  Dot: Integer;
  Index: Integer;
  Entry: string;
begin
  for Index := 0 to High(FListed) do
  begin
    Entry := FListed[Index];
    Dot := LastDelimiter('.', Entry);
    if Dot = 0 then
      Continue;
    ACatalog.RegisterTest(AProject, AContainer,
      Copy(Entry, 1, Dot - 1), Copy(Entry, Dot + 1, Length(Entry) - Dot),
      AContext);
  end;
end;

function TTyTestAdapter.ListedCount: Integer;
begin
  Result := Length(FListed);
end;

function TTyTestAdapter.ListedName(AIndex: Integer): string;
begin
  Result := FListed[AIndex];
end;

function TTyTestAdapter.CompletedCount: Integer;
begin
  Result := Length(FCompletedNames);
end;

function TTyTestAdapter.CompletedName(AIndex: Integer): string;
begin
  Result := FCompletedNames[AIndex];
end;

function TTyTestAdapter.CompletedState(AIndex: Integer): string;
begin
  Result := FCompletedStates[AIndex];
end;

end.
