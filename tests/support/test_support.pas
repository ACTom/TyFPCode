unit test_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, fpcunit, tyfpcode.core.process;

const
  TestTreeRemovalDeadlineMs = QWord(30000);
  TimedTries = 5;

type
  TTimedWork = function: Int64 of object;

  TKeptSettings = class
  private
    FExisted: Boolean;
    FPath: string;
    FText: RawByteString;
  public
    constructor Create;
    procedure PutBack;
  end;

function FastestMs(AWork: TTimedWork; ABudgetMs: Int64): Int64;
function TreeContents(const ARoot: string): string;
function CountOwnedComponents(AOwner: TComponent;
  AClass: TComponentClass): Integer;
function FindOwnedComponent(AOwner: TComponent;
  const AName: string): TComponent;
function FindOwnedComponentOfClass(AOwner: TComponent;
  AClass: TComponentClass): TComponent;
function CreateTestDirectory(const APrefix: string): string;
function RepositoryRoot: string;
function TestsDirectory: string;
function FixtureSourcePath(const AName: string): string;
function DebugFixturePath(const AName: string): string;
function LazBuildFixturePath(const AName: string): string;
function LpgFixturePath(const AName: string): string;
function LpkFixturePath(const AName: string): string;
function LpiFixturePath(const AName: string): string;
function ReadTestFile(const APath: string): RawByteString;
function RemoveTestTree(const APath: string; ADeadline: QWord;
  out AFailedPath: string): Boolean;
procedure CopyTestFile(const ASource, ADestination: string);
procedure WriteTestFile(const APath: string; const ABytes: RawByteString);
function StartRunningCopyOfTheTests(const APath: string): TProcess;
procedure StopRunningCopy(var AProcess: TProcess);
function RunTestGit(const ADirectory: string;
  const AArguments: array of string; out AOutput: UTF8String): Integer;
procedure BuildTestConflictRepo(const ARoot: string;
  const AFileNames: array of string;
  const ABase, AOurs, ATheirs: RawByteString);

implementation

uses
  md5, tyfpcode.core.settings;

constructor TKeptSettings.Create;
begin
  inherited Create;
  FPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FExisted := FileExists(FPath);
  if FExisted then
    FText := ReadTestFile(FPath);
end;

procedure TKeptSettings.PutBack;
begin
  if FExisted then
    WriteTestFile(FPath, FText)
  else if FileExists(FPath) then
    SysUtils.DeleteFile(FPath);
end;

function FastestMs(AWork: TTimedWork; ABudgetMs: Int64): Int64;
var
  Index: Integer;
  Spent: Int64;
begin
  Result := High(Int64);
  for Index := 1 to TimedTries do
  begin
    Spent := AWork();
    if Spent < Result then
      Result := Spent;
    if Result < ABudgetMs then
      Exit;
  end;
end;

function StartRunningCopyOfTheTests(const APath: string): TProcess;
var
  Source, Target: TFileStream;
begin
  Source := TFileStream.Create(ParamStr(0), fmOpenRead or fmShareDenyNone);
  try
    Target := TFileStream.Create(APath, fmCreate);
    try
      Target.CopyFrom(Source, 0);
    finally
      Target.Free;
    end;
  finally
    Source.Free;
  end;
  Result := TProcess.Create(nil);
  Result.Executable := APath;
  Result.Parameters.Add('--ty-tree-sleeper');
  Result.Options := [poNoConsole];
  Result.Execute;
end;

procedure StopRunningCopy(var AProcess: TProcess);
begin
  if not Assigned(AProcess) then
    Exit;
  if AProcess.Running then
  begin
    AProcess.Terminate(0);
    AProcess.WaitOnExit;
  end;
  FreeAndNil(AProcess);
end;

function TreeContents(const ARoot: string): string;
var
  Files: TStringList;

  procedure Collect(const AFolder: string);
  var
    Entry: TSearchRec;
    Path: string;
  begin
    if FindFirst(AFolder + '*', faAnyFile, Entry) = 0 then
      try
        repeat
          if (Entry.Name = '.') or (Entry.Name = '..') then
            Continue;
          Path := AFolder + Entry.Name;
          if (Entry.Attr and faDirectory) <> 0 then
            Collect(IncludeTrailingPathDelimiter(Path))
          else
            Files.Add(ExtractRelativePath(ARoot, Path) + ' ' +
              MD5Print(MD5String(ReadTestFile(Path))));
        until FindNext(Entry) <> 0;
      finally
        FindClose(Entry);
      end;
  end;

begin
  Files := TStringList.Create;
  try
    Collect(IncludeTrailingPathDelimiter(ARoot));
    Files.Sort;
    Result := Files.Text;
  finally
    Files.Free;
  end;
end;

function CountOwnedComponents(AOwner: TComponent;
  AClass: TComponentClass): Integer;
var
  Index: Integer;
begin
  Result := 0;
  if not Assigned(AOwner) then
    Exit;
  for Index := 0 to AOwner.ComponentCount - 1 do
  begin
    if AOwner.Components[Index] is AClass then
      Inc(Result);
    Result := Result + CountOwnedComponents(AOwner.Components[Index], AClass);
  end;
end;

function FindOwnedComponent(AOwner: TComponent;
  const AName: string): TComponent;
var
  Index: Integer;
begin
  Result := nil;
  if not Assigned(AOwner) then
    Exit;
  for Index := 0 to AOwner.ComponentCount - 1 do
  begin
    if SameText(AOwner.Components[Index].Name, AName) then
      Exit(AOwner.Components[Index]);
    Result := FindOwnedComponent(AOwner.Components[Index], AName);
    if Assigned(Result) then
      Exit;
  end;
end;

function FindOwnedComponentOfClass(AOwner: TComponent;
  AClass: TComponentClass): TComponent;
var
  Index: Integer;
begin
  Result := nil;
  if not Assigned(AOwner) then
    Exit;
  for Index := 0 to AOwner.ComponentCount - 1 do
  begin
    if AOwner.Components[Index] is AClass then
      Exit(AOwner.Components[Index]);
    Result := FindOwnedComponentOfClass(AOwner.Components[Index], AClass);
    if Assigned(Result) then
      Exit;
  end;
end;

const
  TestTreeRetryIntervalMs = 10;

var
  TestDirectorySerial: LongInt;

function DeleteWithRetry(const APath: string; ADeadline: QWord): Boolean;
begin
  repeat
    FileSetAttr(APath, 0);
    if SysUtils.DeleteFile(APath) or not FileExists(APath) then
      Exit(True);
    Sleep(TestTreeRetryIntervalMs);
  until GetTickCount64 >= ADeadline;
  Result := not FileExists(APath);
end;

function RemoveDirWithRetry(const APath: string; ADeadline: QWord): Boolean;
begin
  repeat
    if RemoveDir(APath) or not DirectoryExists(APath) then
      Exit(True);
    Sleep(TestTreeRetryIntervalMs);
  until GetTickCount64 >= ADeadline;
  Result := not DirectoryExists(APath);
end;

function RemoveTestTree(const APath: string; ADeadline: QWord;
  out AFailedPath: string): Boolean;
var
  Entry: string;
  Info: TSearchRec;
begin
  AFailedPath := '';
  Result := True;
  if not DirectoryExists(APath) then
    Exit;
  if FindFirst(IncludeTrailingPathDelimiter(APath) + '*', faAnyFile,
    Info) = 0 then
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      Entry := IncludeTrailingPathDelimiter(APath) + Info.Name;
      if (Info.Attr and faDirectory) <> 0 then
      begin
        if not RemoveTestTree(Entry, ADeadline, AFailedPath) then
          Exit(False);
      end
      else if not DeleteWithRetry(Entry, ADeadline) then
      begin
        AFailedPath := Entry;
        Exit(False);
      end;
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
  if not RemoveDirWithRetry(APath, ADeadline) then
  begin
    AFailedPath := APath;
    Exit(False);
  end;
end;

function CreateTestDirectory(const APrefix: string): string;
begin
  repeat
    Result := IncludeTrailingPathDelimiter(GetTempDir(False)) + APrefix +
      IntToStr(GetProcessID) + '-' + IntToHex(GetTickCount64, 16) + '-' +
      IntToStr(InterlockedIncrement(TestDirectorySerial));
  until not DirectoryExists(Result);
  if not ForceDirectories(Result) then
    raise EInOutError.Create('Could not create the test directory ' + Result);
end;

function RepositoryRoot: string;
var
  Candidate: string;
  Parent: string;
begin
  Candidate := ExtractFilePath(ExpandFileName(ParamStr(0)));
  while not DirectoryExists(Candidate + 'tests' + PathDelim + 'fixtures') do
  begin
    Parent := ExtractFilePath(ExcludeTrailingPathDelimiter(Candidate));
    if Parent = Candidate then
      raise Exception.Create('the repository root was not found above ' +
        ParamStr(0));
    Candidate := Parent;
  end;
  Result := Candidate;
end;

function TestsDirectory: string;
begin
  Result := RepositoryRoot + 'tests' + PathDelim;
end;

function FixtureSourcePath(const AName: string): string;
begin
  Result := TestsDirectory + 'fixtures' + PathDelim + AName +
    PathDelim + AName + '.lpr';
end;

function DebugFixturePath(const AName: string): string;
begin
  Result := TestsDirectory + 'fixtures' + PathDelim + 'debug' +
    PathDelim + AName;
end;

function LazBuildFixturePath(const AName: string): string;
begin
  Result := TestsDirectory + 'fixtures' + PathDelim +
    'lazbuild' + PathDelim + AName;
end;

function LpgFixturePath(const AName: string): string;
begin
  Result := TestsDirectory + 'fixtures' + PathDelim + 'lpg' +
    PathDelim + AName;
end;

function LpkFixturePath(const AName: string): string;
begin
  Result := TestsDirectory + 'fixtures' + PathDelim + 'lpk' +
    PathDelim + AName;
end;

function LpiFixturePath(const AName: string): string;
begin
  Result := TestsDirectory + 'fixtures' + PathDelim + 'lpi' +
    PathDelim + AName;
end;

procedure CopyTestFile(const ASource, ADestination: string);
var
  Destination, Source: TFileStream;
begin
  Source := TFileStream.Create(ASource, fmOpenRead or fmShareDenyWrite);
  try
    Destination := TFileStream.Create(ADestination, fmCreate);
    try
      if Source.Size > 0 then
        Destination.CopyFrom(Source, Source.Size);
    finally
      Destination.Free;
    end;
  finally
    Source.Free;
  end;
end;

function ReadTestFile(const APath: string): RawByteString;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure WriteTestFile(const APath: string; const ABytes: RawByteString);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(ABytes) > 0 then
      Stream.WriteBuffer(ABytes[1], Length(ABytes));
  finally
    Stream.Free;
  end;
end;

function RunTestGit(const ADirectory: string;
  const AArguments: array of string; out AOutput: UTF8String): Integer;
const
  TimeoutMs = QWord(60000);
var
  Deadline: QWord;
  Executable: string;
  Full: TProcessArguments;
  I: Integer;
  Session: TTyProcessTreeSession;
  Spec: TProcessSpec;
begin
  Executable := FileSearch('git.exe', SysUtils.GetEnvironmentVariable('PATH'));
  TAssert.AssertTrue('git.exe is required by the fixture', Executable <> '');
  SetLength(Full, Length(AArguments) + 8);
  Full[0] := '-c';
  Full[1] := 'core.autocrlf=false';
  Full[2] := '-c';
  Full[3] := 'user.email=tyfpcode@example.invalid';
  Full[4] := '-c';
  Full[5] := 'user.name=TyFPCode Fixture';
  Full[6] := '-c';
  Full[7] := 'commit.gpgsign=false';
  for I := 0 to High(AArguments) do
    Full[8 + I] := AArguments[I];
  Spec.Executable := Executable;
  Spec.Arguments := Full;
  Spec.WorkingDirectory := ADirectory;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(Spec);
    Deadline := GetTickCount64 + TimeoutMs;
    while Session.Running do
    begin
      Session.Poll;
      if Session.Running then
      begin
        if GetTickCount64 >= Deadline then
          TAssert.Fail('the fixture git command timed out in ' + ADirectory);
        Sleep(5);
      end;
    end;
    Session.Poll;
    AOutput := Session.StdOutText;
    Result := Session.ExitCode;
  finally
    Session.Free;
  end;
end;

procedure RunTestGitOk(const ADirectory: string;
  const AArguments: array of string);
var
  Output: UTF8String;
begin
  TAssert.AssertEquals('the fixture git command succeeds in ' + ADirectory,
    0, RunTestGit(ADirectory, AArguments, Output));
end;

procedure WriteEach(const ARoot: string; const AFileNames: array of string;
  const ABytes: RawByteString);
var
  I: Integer;
begin
  for I := 0 to High(AFileNames) do
    WriteTestFile(IncludeTrailingPathDelimiter(ARoot) + AFileNames[I],
      ABytes);
end;

procedure BuildTestConflictRepo(const ARoot: string;
  const AFileNames: array of string;
  const ABase, AOurs, ATheirs: RawByteString);
var
  Output: UTF8String;
begin
  TAssert.AssertTrue('the fixture root is created: ' + ARoot,
    ForceDirectories(ARoot));
  WriteEach(ARoot, AFileNames, ABase);
  RunTestGitOk(ARoot, ['init', '-b', 'main']);
  RunTestGitOk(ARoot, ['add', '-A']);
  RunTestGitOk(ARoot, ['commit', '-m', 'baseline']);
  RunTestGitOk(ARoot, ['checkout', '-b', 'side']);
  WriteEach(ARoot, AFileNames, ATheirs);
  RunTestGitOk(ARoot, ['add', '-A']);
  RunTestGitOk(ARoot, ['commit', '-m', 'theirs change']);
  RunTestGitOk(ARoot, ['checkout', 'main']);
  WriteEach(ARoot, AFileNames, AOurs);
  RunTestGitOk(ARoot, ['add', '-A']);
  RunTestGitOk(ARoot, ['commit', '-m', 'ours change']);
  TAssert.AssertTrue('the fixture merge leaves a conflict',
    RunTestGit(ARoot, ['merge', 'side'], Output) <> 0);
end;

end.
