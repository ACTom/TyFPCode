unit tyfpcode.design.profiles;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

type
  TTyDesignerGenerationHealth = (dghQueued, dghHealthy, dghFailed);

  TTyDesignerGeneration = record
    Fingerprint: string;
    OutputDirectory: string;
    LogPath: string;
    Health: TTyDesignerGenerationHealth;
    Reason: string;
  end;

  TTyDesignerGenerations = array of TTyDesignerGeneration;

  TTyDesignerProfileSupervisor = class
  private
    FActive: Integer;
    FBuilders: array of ITyProcessRunner;
    FGenerations: TTyDesignerGenerations;
    FProcesses: ITyProcessFactory;
    FRoot: string;
    FSerial: Integer;
    function IndexOfFingerprint(const AFingerprint: string): Integer;
    function FirstMissing(const ADesired, ARegistered: array of string): string;
    function IsRegistered(const ARegistered: array of string;
      const AClassName: string): Boolean;
    procedure WriteLog(const APath, AContent: string);
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const ARoot: string);
    function QueueGeneration(const AFingerprint: string;
      out AOutputDirectory: string; out AReason: string): Boolean;
    function RecordHealth(const AFingerprint: string; ASelftestExit: Integer;
      const ADesiredClasses, ARegisteredClasses: array of string;
      out AReason: string): Boolean;
    function ActiveGeneration(out AFingerprint,
      AOutputDirectory: string): Boolean;
    function Generations: TTyDesignerGenerations;
  end;

implementation

uses
  tyfpcode.design.protocol;

constructor TTyDesignerProfileSupervisor.Create(
  const AProcesses: ITyProcessFactory; const ARoot: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FRoot := ARoot;
  FActive := -1;
  ForceDirectories(FRoot);
end;

function TTyDesignerProfileSupervisor.IndexOfFingerprint(
  const AFingerprint: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FGenerations) do
    if FGenerations[Index].Fingerprint = AFingerprint then
      Exit(Index);
  Result := -1;
end;

function TTyDesignerProfileSupervisor.IsRegistered(
  const ARegistered: array of string; const AClassName: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(ARegistered) do
    if ARegistered[Index] = AClassName then
      Exit(True);
  Result := False;
end;

function TTyDesignerProfileSupervisor.FirstMissing(
  const ADesired, ARegistered: array of string): string;
var
  Index: Integer;
begin
  for Index := 0 to High(ADesired) do
    if not IsRegistered(ARegistered, ADesired[Index]) then
      Exit(ADesired[Index]);
  Result := '';
end;

procedure TTyDesignerProfileSupervisor.WriteLog(const APath,
  AContent: string);
var
  Payload: RawByteString;
  Stream: TFileStream;
begin
  Payload := RawByteString(AContent);
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(Payload) > 0 then
      Stream.WriteBuffer(Payload[1], Length(Payload));
  finally
    Stream.Free;
  end;
end;

function TTyDesignerProfileSupervisor.QueueGeneration(
  const AFingerprint: string; out AOutputDirectory: string;
  out AReason: string): Boolean;
var
  Existing: Integer;
  Fresh: string;
  Log: string;
  Runner: ITyProcessRunner;
  Slot: Integer;
  Spec: TProcessSpec;
begin
  AOutputDirectory := '';
  Result := False;
  if AFingerprint = '' then
  begin
    AReason := 'the fingerprint is missing and was refused.';
    Exit;
  end;
  if not TTyDesignerProtocol.ProfileKeyIsValid(AFingerprint) then
  begin
    AReason := 'the profile key "' + AFingerprint +
      '" is not a valid m19profile/v1 key and was refused.';
    Exit;
  end;
  Existing := IndexOfFingerprint(AFingerprint);
  if Existing >= 0 then
  begin
    AOutputDirectory := FGenerations[Existing].OutputDirectory;
    AReason := '';
    Exit(True);
  end;
  Inc(FSerial);
  Fresh := IncludeTrailingPathDelimiter(FRoot) + 'generation-' +
    IntToStr(FSerial);
  if not ForceDirectories(Fresh) then
  begin
    AReason := 'the output directory "' + Fresh +
      '" could not be created and was refused.';
    Exit;
  end;
  Log := IncludeTrailingPathDelimiter(Fresh) + 'generation.log';
  WriteLog(Log, 'queued ' + AFingerprint + #10);
  Runner := FProcesses.CreateRunner;
  Spec.Executable := 'lazbuild';
  SetLength(Spec.Arguments, 2);
  Spec.Arguments[0] := '--build-profile=' + AFingerprint;
  Spec.Arguments[1] := '--output=' + Fresh;
  Spec.WorkingDirectory := FRoot;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  SetLength(Spec.Environment, 0);
  Runner.Start(Spec);
  Slot := Length(FBuilders);
  SetLength(FBuilders, Slot + 1);
  FBuilders[Slot] := Runner;
  Slot := Length(FGenerations);
  SetLength(FGenerations, Slot + 1);
  FGenerations[Slot].Fingerprint := AFingerprint;
  FGenerations[Slot].OutputDirectory := Fresh;
  FGenerations[Slot].LogPath := Log;
  FGenerations[Slot].Health := dghQueued;
  FGenerations[Slot].Reason := '';
  AOutputDirectory := Fresh;
  AReason := '';
  Result := True;
end;

function TTyDesignerProfileSupervisor.RecordHealth(
  const AFingerprint: string; ASelftestExit: Integer;
  const ADesiredClasses, ARegisteredClasses: array of string;
  out AReason: string): Boolean;
var
  At: Integer;
  DesiredIndex: Integer;
  LogText: string;
  Missing: string;
begin
  Result := False;
  At := IndexOfFingerprint(AFingerprint);
  if At < 0 then
  begin
    AReason := 'the generation "' + AFingerprint +
      '" is unknown and was refused.';
    Exit;
  end;
  if ASelftestExit <> 0 then
  begin
    FGenerations[At].Health := dghFailed;
    FGenerations[At].Reason := 'the selftest for "' + AFingerprint +
      '" exited with ' + IntToStr(ASelftestExit) + ' and was refused.';
    LogText := 'selftest exit ' + IntToStr(ASelftestExit) + ' for ' +
      AFingerprint + #10;
    for DesiredIndex := 0 to High(ADesiredClasses) do
      LogText := LogText + 'desired ' + ADesiredClasses[DesiredIndex] +
        #10;
    WriteLog(FGenerations[At].LogPath, LogText);
    AReason := FGenerations[At].Reason;
    Exit;
  end;
  Missing := FirstMissing(ADesiredClasses, ARegisteredClasses);
  if Missing <> '' then
  begin
    FGenerations[At].Health := dghFailed;
    FGenerations[At].Reason := 'the class "' + Missing +
      '" was not registered and was refused.';
    LogText := 'missing ' + Missing + ' for ' + AFingerprint + #10;
    for DesiredIndex := 0 to High(ADesiredClasses) do
      LogText := LogText + 'desired ' + ADesiredClasses[DesiredIndex] +
        #10;
    WriteLog(FGenerations[At].LogPath, LogText);
    AReason := FGenerations[At].Reason;
    Exit;
  end;
  FGenerations[At].Health := dghHealthy;
  FGenerations[At].Reason := '';
  LogText := 'ok ' + AFingerprint + #10;
  for DesiredIndex := 0 to High(ADesiredClasses) do
    LogText := LogText + 'registered ' +
      ADesiredClasses[DesiredIndex] + #10;
  WriteLog(FGenerations[At].LogPath, LogText);
  FActive := At;
  AReason := '';
  Result := True;
end;

function TTyDesignerProfileSupervisor.ActiveGeneration(
  out AFingerprint, AOutputDirectory: string): Boolean;
begin
  AFingerprint := '';
  AOutputDirectory := '';
  Result := False;
  if (FActive < 0) or (FActive > High(FGenerations)) then
    Exit;
  AFingerprint := FGenerations[FActive].Fingerprint;
  AOutputDirectory := FGenerations[FActive].OutputDirectory;
  Result := True;
end;

function TTyDesignerProfileSupervisor.Generations: TTyDesignerGenerations;
begin
  Result := Copy(FGenerations, 0, Length(FGenerations));
end;

end.
