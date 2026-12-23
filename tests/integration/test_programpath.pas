unit test_programpath;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, fpcunit, testregistry;

type
  TProgramPathTests = class(TTestCase)
  private
    FRoot: string;
    procedure WriteProject;
    function Ask(const AMode: string): TProcess;
    function AnswerOf(AAsked: TProcess): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ThePathIsTheOneLazarusUses;
  end;

implementation

uses
  tyfpcode.build.directfpc, tyfpcode.build.lazbuild, tyfpcode.core.project,
  tyfpcode.core.toolchain, tyfpcode.lazarus.lpiprovider, test_support;

const
  AnswerDeadlineMs = 60000;
  Modes: array[0..9] of string = ('Default', 'Bare', 'Named', 'Folder',
    'Rooted', 'Win32', 'Linux', 'Library', 'LinuxLibrary', 'Plain');
  Options: array[1..9] of string = (
    '<Version Value="11"/>',
    '<Target><Filename Value="out/$(BuildMode)/other"/></Target>',
    '<SearchPaths><UnitOutputDirectory Value="units/$(TargetOS)"/>' +
      '</SearchPaths>',
    '<SearchPaths><UnitOutputDirectory Value="$(ProjPath)/deep/units"/>' +
      '</SearchPaths>',
    '<SearchPaths><UnitOutputDirectory ' +
      'Value="lib/$(TargetCPU)-$(TargetOS)"/></SearchPaths>' +
      '<CodeGeneration><TargetCPU Value="i386"/>' +
      '<TargetOS Value="win32"/></CodeGeneration>',
    '<Target><Filename Value="out/tool"/></Target>' +
      '<CodeGeneration><TargetCPU Value="aarch64"/>' +
      '<TargetOS Value="linux"/></CodeGeneration>',
    '<Linking><Options><ExecutableType Value="Library"/></Options>' +
      '</Linking>',
    '<Target><Filename Value="out/Shared"/></Target>' +
      '<CodeGeneration><TargetOS Value="linux"/></CodeGeneration>' +
      '<Linking><Options><ExecutableType Value="Library"/></Options>' +
      '</Linking>',
    '<Target><Filename Value="out/tool.cgi" ApplyConventions="False"/>' +
      '</Target>');

procedure TProgramPathTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-programpath-'));
end;

procedure TProgramPathTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the project is removed: ' + FailedPath, Removed);
end;

procedure TProgramPathTests.WriteProject;
var
  Index: Integer;
  Text: string;
begin
  Text := '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectOptions><Version Value="12"/>' +
    '<General><MainUnit Value="0"/></General><BuildModes>' +
    '<Item Name="Default" Default="True"/>';
  for Index := Low(Options) to High(Options) do
    Text := Text + '<Item Name="' + Modes[Index] + '"><CompilerOptions>' +
      Options[Index] + '</CompilerOptions></Item>';
  Text := Text + '</BuildModes><Units><Unit><Filename Value="tool.lpr"/>' +
    '<IsPartOfProject Value="True"/></Unit></Units></ProjectOptions>' +
    '<CompilerOptions><Version Value="11"/><SearchPaths>' +
    '<UnitOutputDirectory Value="lib/$(TargetCPU)-$(TargetOS)"/>' +
    '</SearchPaths></CompilerOptions></CONFIG>'#10;
  WriteTestFile(FRoot + 'demo.lpi', Text);
  WriteTestFile(FRoot + 'tool.lpr', 'program tool;'#10'begin'#10'end.'#10);
end;

function TProgramPathTests.Ask(const AMode: string): TProcess;
var
  Origin: TTyToolchainOrigin;
begin
  Result := TProcess.Create(nil);
  Result.Executable := FindLazBuildCandidate(Origin);
  AssertTrue('lazbuild is found', Result.Executable <> '');
  ForceDirectories(FRoot + 'config' + AMode);
  Result.Parameters.Add('--pcp=' + FRoot + 'config' + AMode);
  Result.Parameters.Add('--bm=' + AMode);
  Result.Parameters.Add('--get-expand-text=$(TargetFile)');
  Result.Parameters.Add(FRoot + 'demo.lpi');
  Result.Options := [poUsePipes, poStderrToOutPut, poNoConsole];
  Result.Execute;
end;

function TProgramPathTests.AnswerOf(AAsked: TProcess): string;
var
  Deadline: QWord;
  Lines: TStringList;
begin
  Deadline := GetTickCount64 + AnswerDeadlineMs;
  while AAsked.Running and (GetTickCount64 < Deadline) do
    Sleep(10);
  AssertFalse('lazbuild answers in time', AAsked.Running);
  Lines := TStringList.Create;
  try
    Lines.LoadFromStream(AAsked.Output);
    AssertTrue('lazbuild says something', Lines.Count > 0);
    Result := Lines[Lines.Count - 1];
  finally
    Lines.Free;
  end;
end;

procedure TProgramPathTests.ThePathIsTheOneLazarusUses;
var
  Asked: array[0..High(Modes)] of TProcess;
  ErrorReason, Ours, Theirs: string;
  Index: Integer;
  Project: TTyProject;
begin
  WriteProject;
  AssertTrue('the project opens', TTyLpiProvider.TryOpen(FRoot + 'demo.lpi',
    Project, ErrorReason));
  FillChar(Asked, SizeOf(Asked), 0);
  Ours := '';
  Theirs := '';
  try
    for Index := 0 to High(Modes) do
      Asked[Index] := Ask(Modes[Index]);
    for Index := 0 to High(Modes) do
    begin
      Theirs := Theirs + Modes[Index] + ' ' + ExtractRelativePath(FRoot,
        AnswerOf(Asked[Index])) + LineEnding;
      Ours := Ours + Modes[Index] + ' ' + ExtractRelativePath(FRoot,
        TLazBuildPlanner.Plan('lazbuild', Project, Modes[Index], '',
        biBuild).ArtifactPath) + LineEnding;
    end;
  finally
    for Index := 0 to High(Modes) do
      Asked[Index].Free;
    Project.Free;
  end;
  AssertEquals('the program of every mode', Theirs, Ours);
end;

initialization
  RegisterTest(TProgramPathTests);

end.
