unit test_debugprograms;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

function DebuggeeSource(const AFileName: string): string;
function DebuggeeLine(const AFileName, ASnippet: string): Integer;
function DebuggeeFormat: string;
function DebuggeeCompilerIsUsual: Boolean;
function DebuggeePath(const AFileName, AFormat: string;
  ATracesMemory: Boolean = False): string;

implementation

uses
  Process, test_support;

const
  RealCompilerPath = 'C:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe';
  CompilerVariable = 'TYFPCODE_DEBUGGEE_FPC';
  FormatVariable = 'TYFPCODE_DEBUGGEE_FORMAT';

var
  Compiled: TStringList;

function DebuggeeSource(const AFileName: string): string;
begin
  Result := ExpandFileName(TestsDirectory + 'fixtures' + PathDelim +
    'debug' + PathDelim + AFileName);
end;

function DebuggeeLine(const AFileName, ASnippet: string): Integer;
var
  Text: TStringList;
begin
  Text := TStringList.Create;
  try
    Text.LoadFromFile(DebuggeeSource(AFileName));
    for Result := 1 to Text.Count do
      if Pos(ASnippet, Text[Result - 1]) > 0 then
        Exit;
  finally
    Text.Free;
  end;
  raise Exception.Create(AFileName + ' has no line with ' + ASnippet);
end;

function DebuggeeFormat: string;
begin
  Result := SysUtils.GetEnvironmentVariable(FormatVariable);
  if Result = '' then
    Result := '-gw3';
end;

function DebuggeeCompilerIsUsual: Boolean;
begin
  Result := SysUtils.GetEnvironmentVariable(CompilerVariable) = '';
end;

function DebuggeePath(const AFileName, AFormat: string;
  ATracesMemory: Boolean): string;
var
  Compiler, Folder, Output: string;
  Options: TStringArray;
begin
  Result := Compiled.Values[AFileName + AFormat];
  if Result <> '' then
    Exit;
  Compiler := SysUtils.GetEnvironmentVariable(CompilerVariable);
  if Compiler = '' then
    Compiler := RealCompilerPath;
  Folder := CreateTestDirectory('tyfpcode-debuggee-');
  Options := ['-MObjFPC', '-Scghi', '-O-', AFormat, '-gl', '-FE' + Folder,
    '-FU' + Folder, DebuggeeSource(AFileName)];
  if ATracesMemory then
    Options := Concat(['-gh'], Options);
  if not RunCommand(Compiler, Options, Output, [poNoConsole]) then
    raise Exception.Create('the program did not compile: ' + Output);
  Result := IncludeTrailingPathDelimiter(Folder) +
    ChangeFileExt(AFileName, '.exe');
  Compiled.Values[AFileName + AFormat] := Result;
end;

procedure RemoveAll;
var
  FailedPath: string;
  Index: Integer;
begin
  for Index := 0 to Compiled.Count - 1 do
    RemoveTestTree(ExtractFileDir(Compiled.ValueFromIndex[Index]),
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  FreeAndNil(Compiled);
end;

initialization
  Compiled := TStringList.Create;

finalization
  RemoveAll;

end.
