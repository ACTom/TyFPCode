unit tyfpcode.diag.collector;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

type
  TTyDiagCollector = class
  private
    FBuffer: string;
    FCollectorPath: string;
    FCrashed: Boolean;
    FDroppedBytes: Int64;
    FLastReason: string;
    FLossReason: string;
    FMarks: array of string;
    FMaxBytes: Int64;
    FMaxEvents: Int64;
    FPaused: Boolean;
    FProcesses: ITyProcessFactory;
    FRunner: ITyProcessRunner;
    FSamples: array of string;
    FStoredBytes: Int64;
    procedure AppendMark(const AText: string);
    procedure AppendSample(const AText: string);
    procedure DispatchLine(const ALine: string);
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const ACollectorPath: string; AMaxBytes, AMaxEvents: Int64);
    function Start(out AReason: string): Boolean;
    procedure Pause;
    procedure Resume;
    procedure RequestMark(const AMark: string);
    procedure RequestStop;
    procedure Poll;
    function SampleText(AIndex: Integer): string;
    function SampleCount: Integer;
    function MarkText(AIndex: Integer): string;
    function MarkCount: Integer;
    property DroppedBytes: Int64 read FDroppedBytes;
    property LossReason: string read FLossReason;
    property LastReason: string read FLastReason;
    property Crashed: Boolean read FCrashed;
  end;

implementation

constructor TTyDiagCollector.Create(const AProcesses: ITyProcessFactory;
  const ACollectorPath: string; AMaxBytes, AMaxEvents: Int64);
begin
  inherited Create;
  FProcesses := AProcesses;
  FCollectorPath := ACollectorPath;
  FMaxBytes := AMaxBytes;
  FMaxEvents := AMaxEvents;
end;

function TTyDiagCollector.Start(out AReason: string): Boolean;
var
  Spec: TProcessSpec;
begin
  FBuffer := '';
  FCrashed := False;
  FDroppedBytes := 0;
  FStoredBytes := 0;
  FLastReason := '';
  FLossReason := '';
  SetLength(FSamples, 0);
  SetLength(FMarks, 0);
  FPaused := False;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  Spec.Executable := FCollectorPath;
  SetLength(Spec.Arguments, 0);
  Spec.WorkingDirectory := '';
  Spec.MaxBufferedBytes := ProcessPassesOutput;
  Spec.KeepInputOpen := True;
  SetLength(Spec.Environment, 0);
  FRunner.Start(Spec);
  AReason := '';
  Result := True;
end;

procedure TTyDiagCollector.Pause;
begin
  FPaused := True;
  if Assigned(FRunner) then
    FRunner.WriteLine('PAUSE');
end;

procedure TTyDiagCollector.Resume;
begin
  FPaused := False;
  if Assigned(FRunner) then
    FRunner.WriteLine('RESUME');
end;

procedure TTyDiagCollector.RequestMark(const AMark: string);
begin
  if Assigned(FRunner) then
    FRunner.WriteLine('MARK ' + AMark);
end;

procedure TTyDiagCollector.RequestStop;
begin
  if Assigned(FRunner) then
    FRunner.RequestStop;
end;

procedure TTyDiagCollector.AppendSample(const AText: string);
var
  Slot: Integer;
begin
  if FStoredBytes + Length(AText) + 1 > FMaxBytes then
  begin
    FDroppedBytes := FDroppedBytes + Length(AText) + 1;
    FLossReason :=
      'trace storage hit its byte bound and older samples were kept.';
    Exit;
  end;
  if Length(FSamples) >= FMaxEvents then
  begin
    FDroppedBytes := FDroppedBytes + Length(AText) + 1;
    FLossReason :=
      'trace storage hit its event bound and older samples were kept.';
    Exit;
  end;
  Slot := Length(FSamples);
  SetLength(FSamples, Slot + 1);
  FSamples[Slot] := AText;
  FStoredBytes := FStoredBytes + Length(AText) + 1;
end;

procedure TTyDiagCollector.AppendMark(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FMarks);
  SetLength(FMarks, Slot + 1);
  FMarks[Slot] := AText;
end;

procedure TTyDiagCollector.DispatchLine(const ALine: string);
begin
  if Copy(ALine, 1, Length('SAMPLE ')) = 'SAMPLE ' then
    AppendSample(Copy(ALine, Length('SAMPLE ') + 1, Length(ALine)))
  else if Copy(ALine, 1, Length('MARK ')) = 'MARK ' then
    AppendMark(Copy(ALine, Length('MARK ') + 1, Length(ALine)));
end;

procedure TTyDiagCollector.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AIsStdErr then
    Exit;
  FBuffer := FBuffer + string(AText);
end;

procedure TTyDiagCollector.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FCrashed := True;
  FLastReason :=
    'the diagnostics collector exited with code ' + IntToStr(AExitCode) +
    ' and finalized partials were kept.';
end;

procedure TTyDiagCollector.Poll;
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

function TTyDiagCollector.SampleText(AIndex: Integer): string;
begin
  Result := FSamples[AIndex];
end;

function TTyDiagCollector.SampleCount: Integer;
begin
  Result := Length(FSamples);
end;

function TTyDiagCollector.MarkText(AIndex: Integer): string;
begin
  Result := FMarks[AIndex];
end;

function TTyDiagCollector.MarkCount: Integer;
begin
  Result := Length(FMarks);
end;

end.
