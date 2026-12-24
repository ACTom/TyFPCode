unit test_optionswitches;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, fpcunit, testregistry;

type
  TOptionSwitchTests = class(TTestCase)
  private
    FRoot: string;
    function CompilerCall(const ALpi: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure LazarusGivesTheCompilerWhatWasChosen;
  end;

implementation

uses
  tyfpcode.core.options, tyfpcode.core.toolchain, tyfpcode.lazarus.lpibook,
  tyfpcode.lazarus.lpioptions, test_support;

const
  AnswerDeadlineMs = 90000;
  ParameterMark = 'Param[';
  UsualCall = '-MObjFPC -Scghi -O1 -g -gl -l -vewnhibq -B';
  PlainProject =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectOptions>'#10 +
    '    <Version Value="12"/>'#10 +
    '    <Units>'#10 +
    '      <Unit>'#10 +
    '        <Filename Value="tool.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10 +
    '      </Unit>'#10 +
    '    </Units>'#10 +
    '  </ProjectOptions>'#10 +
    '  <CompilerOptions>'#10 +
    '    <Version Value="11"/>'#10 +
    '  </CompilerOptions>'#10 +
    '</CONFIG>'#10;

  Chosen: array[0..29, 0..2] of string = (
    ('Parsing/SyntaxOptions/SyntaxMode/Value', 'Delphi', '-MDelphi|'),
    ('Parsing/Style/Value', '1', '-Rintel|'),
    ('Parsing/SyntaxOptions/IncludeAssertionCode/Value', 'True', '-S|a'),
    ('Parsing/SyntaxOptions/CStyleMacros/Value', 'True', '-S|m'),
    ('Parsing/SyntaxOptions/InitConstructor/Value', 'True', '-S|s'),
    ('Parsing/SyntaxOptions/TypedAddress/Value', 'True', '-S|y'),
    ('CodeGeneration/Checks/IOChecks/Value', 'True', '-C|i'),
    ('CodeGeneration/Checks/RangeChecks/Value', 'True', '-C|r'),
    ('CodeGeneration/Checks/OverflowChecks/Value', 'True', '-C|o'),
    ('CodeGeneration/Checks/StackChecks/Value', 'True', '-C|t'),
    ('CodeGeneration/VerifyObjMethodCallValidity/Value', 'True', '-C|R'),
    ('CodeGeneration/SmartLinkUnit/Value', 'True', '-C|X'),
    ('CodeGeneration/RelocatableUnit/Value', 'True', '-W|R'),
    ('CodeGeneration/HeapSize/Value', '4000000', '-Ch4000000|'),
    ('CodeGeneration/StackSize/Value', '2000000', '-Cs2000000|'),
    ('CodeGeneration/Optimizations/OptimizationLevel/Value', '3', '-O|3'),
    ('CodeGeneration/Optimizations/VariablesInRegisters/Value', 'True',
      '-OoREGVAR|'),
    ('CodeGeneration/Optimizations/UncertainOptimizations/Value', 'True',
      '-OoUNCERTAIN|'),
    ('CodeGeneration/SmallerCode/Value', 'True', '-O|s'),
    ('Linking/Debugging/DebugInfoType/Value', 'dsDwarf3', '-gw3|'),
    ('Linking/Debugging/UseHeaptrc/Value', 'True', '-g|h'),
    ('Linking/Debugging/TrashVariables/Value', 'True', '-g|t'),
    ('Linking/Debugging/StripSymbols/Value', 'True', '-Xs|'),
    ('Linking/LinkSmart/Value', 'True', '-XX|'),
    ('Linking/Options/Win32/GraphicApplication/Value', 'True', '-WG|'),
    ('Other/CompilerMessages/IgnoredMessages', '5024'#10'6058',
      '-vm|5024'),
    ('Other/ConfigFile/StopAfterErrCount/Value', '7', '-Se7|'),
    ('SearchPaths/UnitOutputDirectory/Value', 'units', '-FE|\units\'),
    ('SearchPaths/IncludeFiles/Value', 'first'#10'second', '-Fi|\second'),
    ('Other/CustomOptions/Value', '-dMARK'#10'-dOTHER', '-dOTHER|'));

procedure TOptionSwitchTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-optionswitches-'));
  ForceDirectories(FRoot + 'config');
  ForceDirectories(FRoot + 'first');
  ForceDirectories(FRoot + 'second');
  WriteTestFile(FRoot + 'tool.lpr', 'program tool;'#10'begin'#10'end.'#10);
end;

procedure TOptionSwitchTests.TearDown;
var
  FailedPath: string;
begin
  RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
    FailedPath);
  inherited TearDown;
end;

function TOptionSwitchTests.CompilerCall(const ALpi: string): string;
var
  Asked: TProcess;
  Deadline: QWord;
  Line, Part, Said: string;
  Lines: TStringList;
  Origin: TTyToolchainOrigin;
begin
  WriteTestFile(FRoot + 'demo.lpi', ALpi);
  Said := '';
  Asked := TProcess.Create(nil);
  Lines := TStringList.Create;
  try
    Asked.Executable := FindLazBuildCandidate(Origin);
    AssertTrue('lazbuild is found', Asked.Executable <> '');
    Asked.Parameters.Add('--pcp=' + FRoot + 'config');
    Asked.Parameters.Add(FRoot + 'demo.lpi');
    Asked.Options := [poUsePipes, poStderrToOutPut, poNoConsole];
    Asked.Execute;
    Deadline := GetTickCount64 + AnswerDeadlineMs;
    while (Asked.Running or (Asked.Output.NumBytesAvailable > 0)) and
      (GetTickCount64 < Deadline) do
    begin
      SetLength(Part, Asked.Output.NumBytesAvailable);
      if Part = '' then
        Sleep(10)
      else
        SetLength(Part, Asked.Output.Read(Part[1], Length(Part)));
      Said := Said + Part;
    end;
    Lines.Text := Said;
    Result := '';
    for Line in Lines do
      if Pos(ParameterMark, Line) > 0 then
        Result := Result + Copy(Line, Pos('="', Line) + 2,
          Length(Line) - Pos('="', Line) - 2) + ' ';
  finally
    Lines.Free;
    Asked.Free;
  end;
end;

function Told(const ACall, ASwitch: string): Boolean;
var
  Head, Tail, Word: string;
begin
  Head := Copy(ASwitch, 1, Pos('|', ASwitch) - 1);
  Tail := Copy(ASwitch, Pos('|', ASwitch) + 1, Length(ASwitch));
  for Word in ACall.Split([' ']) do
    if (Copy(Word, 1, Length(Head)) = Head) and ((Tail = '') or
      (Pos(Tail, Copy(Word, Length(Head) + 1, Length(Word))) > 0)) then
      Exit(True);
  Result := False;
end;

procedure TOptionSwitchTests.LazarusGivesTheCompilerWhatWasChosen;
var
  Call, Reason: string;
  Index: Integer;
  Options: TTyLpiOptions;
  Store: ITyOptionStore;
begin
  Options := TTyLpiOptions.Create(PlainProject, FRoot);
  Store := Options;
  for Index := 0 to High(Chosen) do
  begin
    AssertFalse(Chosen[Index, 2] + ' is not what Lazarus gives anyway',
      Told(UsualCall, Chosen[Index, 2]));
    AssertTrue(Chosen[Index, 0] + ': ' + Reason, Options.SetValue(AnyMode +
      Chosen[Index, 0], Chosen[Index, 1], Reason));
  end;
  Call := CompilerCall(Options.AppliedTo(PlainProject));
  for Index := 0 to High(Chosen) do
    AssertTrue(Chosen[Index, 0] + ' gives ' + Chosen[Index, 2] + ' in ' +
      Call, Told(Call, Chosen[Index, 2]));
  for Index := 0 to High(Chosen) do
    Store.Reset(AnyMode + Chosen[Index, 0]);
  AssertFalse('and all of it can be taken back', Options.Modified);
end;

initialization
  RegisterTest(TOptionSwitchTests);

end.
