unit test_project_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.project;

procedure CreateTemplateProject(const ATemplateId, AName, AFolder: string);
function InstallFakeCompiler(const AFolder: string;
  const APlatforms: array of string): string;
function ProgramAt(const APath: string): TTyProjectOutput;
function ProgramShows(const AProgram, ATitle: string;
  out ASeen: string): Boolean;

implementation

uses
  Windows, Process, fpcunit, tyfpcode.create.builtin, tyfpcode.create.manifest,
  tyfpcode.create.plan, test_support;

function ProgramAt(const APath: string): TTyProjectOutput;
begin
  Result := Default(TTyProjectOutput);
  Result.TargetPath := APath;
end;

procedure CreateTemplateProject(const ATemplateId, AName, AFolder: string);
var
  Catalog: TTyTemplateCatalog;
  Done: TTyCreationResult;
  Flow: TTyCreationFlow;
  Input, Reason: string;
  Plan: TTyGenerationPlan;
begin
  Input := 'ProjectName';
  if ATemplateId = BuiltinLibraryId then
    Input := 'LibraryName'
  else if ATemplateId = BuiltinPackageId then
    Input := 'PackageName';
  Catalog := TTyTemplateCatalog.Create;
  Flow := TTyCreationFlow.Create(Catalog, nil, nil);
  try
    RegisterBuiltinTemplates(Catalog);
    TAssert.AssertTrue(Flow.SelectTemplate(ATemplateId, Reason));
    TAssert.AssertTrue(Flow.SetInput(Input, AName, Reason));
    Plan := Flow.BuildPlan(Reason);
    try
      TAssert.AssertNotNull(AName + ' is planned: ' + Reason, Plan);
      Done := Flow.CommitPlan(Plan, ExcludeTrailingPathDelimiter(AFolder) +
        '-staging', AFolder, nil);
      TAssert.AssertTrue(AName + ' is created: ' + Done.Error, Done.Success);
    finally
      Plan.Free;
    end;
  finally
    Flow.Free;
    Catalog.Free;
  end;
end;

function InstallFakeCompiler(const AFolder: string;
  const APlatforms: array of string): string;
var
  Bin, Name: string;
begin
  Bin := IncludeTrailingPathDelimiter(AFolder) + SetDirSeparators(
    'fpc/bin/i386-win32/');
  ForceDirectories(Bin);
  for Name in TStringArray.Create('fpc', 'ppc386', 'ppcrossx64',
    'ppcrossa64') do
    WriteTestFile(Bin + Name + '.exe', '');
  for Name in APlatforms do
  begin
    ForceDirectories(IncludeTrailingPathDelimiter(AFolder) +
      SetDirSeparators('fpc/units/' + Name + '/rtl'));
    WriteTestFile(IncludeTrailingPathDelimiter(AFolder) + SetDirSeparators(
      'fpc/units/' + Name + '/rtl/system.ppu'), '');
  end;
  Result := Bin + 'fpc.exe';
end;

type
  TTitleSearch = record
    ProcessId: DWORD;
    Titles: string;
  end;
  PTitleSearch = ^TTitleSearch;

function TakeText(AWindow: HWND; AData: LPARAM): BOOL; stdcall;
var
  Text: array[0..511] of WideChar;
begin
  Result := True;
  Text[0] := #0;
  GetWindowTextW(AWindow, @Text[0], Length(Text));
  if Text[0] <> #0 then
    PTitleSearch(AData)^.Titles := PTitleSearch(AData)^.Titles + ' <' +
      UTF8Encode(UnicodeString(PWideChar(@Text[0]))) + '>';
end;

function TakeTitle(AWindow: HWND; AData: LPARAM): BOOL; stdcall;
var
  Owner: DWORD;
  Text: array[0..127] of WideChar;
begin
  Result := True;
  Owner := 0;
  GetWindowThreadProcessId(AWindow, Owner);
  if (Owner <> PTitleSearch(AData)^.ProcessId) or
    not IsWindowVisible(AWindow) then
    Exit;
  Text[0] := #0;
  GetWindowTextW(AWindow, @Text[0], Length(Text));
  PTitleSearch(AData)^.Titles := PTitleSearch(AData)^.Titles + '|' +
    UTF8Encode(UnicodeString(PWideChar(@Text[0])));
  EnumChildWindows(AWindow, @TakeText, AData);
end;

function ProgramShows(const AProgram, ATitle: string;
  out ASeen: string): Boolean;
const
  ShowDeadlineMs = 60000;
var
  Deadline: QWord;
  Running: TProcess;
  Search: TTitleSearch;
begin
  Running := TProcess.Create(nil);
  try
    Running.Executable := AProgram;
    Running.Options := [poNoConsole];
    Running.Execute;
    Search.ProcessId := Running.ProcessID;
    Deadline := GetTickCount64 + ShowDeadlineMs;
    repeat
      Sleep(100);
      Search.Titles := '';
      EnumWindows(@TakeTitle, LPARAM(@Search));
    until (Pos('|' + ATitle, Search.Titles) > 0) or
      (Pos('<Abort>', Search.Titles) > 0) or not Running.Running or
      (GetTickCount64 >= Deadline);
    ASeen := Search.Titles;
    Result := Running.Running and (Pos('|' + ATitle, ASeen) > 0) and
      (Pos('<Abort>', ASeen) = 0);
  finally
    Running.Terminate(0);
    Running.WaitOnExit;
    Running.Free;
  end;
end;

end.
