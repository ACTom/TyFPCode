unit tyfpcode.build.platforms;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

type
  TTyPlatform = record
    Cpu: string;
    Os: string;
    Compiler: string;
    function Caption: string;
    function Name: string;
  end;

  TTyPlatforms = array of TTyPlatform;

function CompilersIn(const AFolders: array of string): TStringArray;
function CompilersNear(const AFolder: string): TStringArray;
function FillBuildMacros(const AText, AMode, ACpu, AOs: string): string;
function FindPlatforms(const ACompilers: array of string): TTyPlatforms;
function PlatformCaption(const ACpu, AOs: string): string;
function PlatformIndex(const APlatforms: TTyPlatforms; const ACpu,
  AOs: string): Integer;
function ProgramFileName(const AName, AOs: string;
  ALibrary: Boolean): string;
function RunsHere(const ACpu, AOs: string): Boolean;
function UsualCompilerFolders: TStringArray;
function WithOwnPlatform(const APlatforms: TTyPlatforms; const ACompiler,
  ACpu, AOs: string): TTyPlatforms;

implementation

{$IFDEF WINDOWS}
uses
  Windows;
{$ENDIF}

type
  TKnownPlatform = record
    Cpu, Os, Caption: string;
  end;

  TProcessorCompiler = record
    Cpu, Own, Cross: string;
  end;

const
  {$IFDEF WINDOWS}
  ProgramEnding = '.exe';
  {$ELSE}
  ProgramEnding = '';
  {$ENDIF}
  CompilersVariable = 'TYFPCODE_COMPILER_FOLDERS';

  KnownPlatforms: array[0..17] of TKnownPlatform = (
    (Cpu: 'i386'; Os: 'win32'; Caption: 'Windows 32-bit'),
    (Cpu: 'x86_64'; Os: 'win64'; Caption: 'Windows 64-bit'),
    (Cpu: 'aarch64'; Os: 'win64'; Caption: 'Windows ARM64'),
    (Cpu: 'x86_64'; Os: 'linux'; Caption: 'Linux x64'),
    (Cpu: 'aarch64'; Os: 'linux'; Caption: 'Linux ARM64'),
    (Cpu: 'arm'; Os: 'linux'; Caption: 'Linux ARM'),
    (Cpu: 'i386'; Os: 'linux'; Caption: 'Linux 32-bit'),
    (Cpu: 'x86_64'; Os: 'darwin'; Caption: 'macOS x64'),
    (Cpu: 'aarch64'; Os: 'darwin'; Caption: 'macOS ARM64'),
    (Cpu: 'x86_64'; Os: 'freebsd'; Caption: 'FreeBSD x64'),
    (Cpu: 'aarch64'; Os: 'android'; Caption: 'Android ARM64'),
    (Cpu: 'arm'; Os: 'android'; Caption: 'Android ARM'),
    (Cpu: 'x86_64'; Os: 'android'; Caption: 'Android x64'),
    (Cpu: 'riscv64'; Os: 'linux'; Caption: ''),
    (Cpu: 'loongarch64'; Os: 'linux'; Caption: ''),
    (Cpu: 'powerpc64'; Os: 'linux'; Caption: ''),
    (Cpu: 'mipsel'; Os: 'linux'; Caption: ''),
    (Cpu: 'wasm32'; Os: 'wasi'; Caption: ''));

  ProcessorCompilers: array[0..8] of TProcessorCompiler = (
    (Cpu: 'i386'; Own: 'ppc386'; Cross: 'ppcross386'),
    (Cpu: 'x86_64'; Own: 'ppcx64'; Cross: 'ppcrossx64'),
    (Cpu: 'aarch64'; Own: 'ppca64'; Cross: 'ppcrossa64'),
    (Cpu: 'arm'; Own: 'ppcarm'; Cross: 'ppcrossarm'),
    (Cpu: 'riscv64'; Own: 'ppcrv64'; Cross: 'ppcrossrv64'),
    (Cpu: 'loongarch64'; Own: 'ppcloongarch64'; Cross: 'ppcrossloongarch64'),
    (Cpu: 'powerpc64'; Own: 'ppcppc64'; Cross: 'ppcrossppc64'),
    (Cpu: 'mipsel'; Own: 'ppcmipsel'; Cross: 'ppcrossmipsel'),
    (Cpu: 'wasm32'; Own: 'ppcwasm32'; Cross: 'ppcrosswasm32'));

function IsWindowsOs(const AOs: string): Boolean;
begin
  Result := SameText(Copy(AOs, 1, 3), 'win');
end;

function IsAppleOs(const AOs: string): Boolean;
begin
  Result := SameText(AOs, 'darwin') or SameText(AOs, 'ios');
end;

function TTyPlatform.Name: string;
begin
  Result := Cpu + '-' + Os;
end;

function TTyPlatform.Caption: string;
begin
  Result := PlatformCaption(Cpu, Os);
end;

function PlatformCaption(const ACpu, AOs: string): string;
var
  Index: Integer;
begin
  for Index := 0 to High(KnownPlatforms) do
    if SameText(KnownPlatforms[Index].Cpu, ACpu) and
      SameText(KnownPlatforms[Index].Os, AOs) and
      (KnownPlatforms[Index].Caption <> '') then
      Exit(KnownPlatforms[Index].Caption);
  Result := ACpu + '-' + AOs;
end;

function PlatformIndex(const APlatforms: TTyPlatforms; const ACpu,
  AOs: string): Integer;
begin
  for Result := 0 to High(APlatforms) do
    if SameText(APlatforms[Result].Cpu, ACpu) and
      SameText(APlatforms[Result].Os, AOs) then
      Exit;
  Result := -1;
end;

function RankOf(const ACpu, AOs: string): Integer;
begin
  for Result := 0 to High(KnownPlatforms) do
    if SameText(KnownPlatforms[Result].Cpu, ACpu) and
      SameText(KnownPlatforms[Result].Os, AOs) then
      Exit;
  Result := Length(KnownPlatforms);
end;

procedure AddPlatform(var APlatforms: TTyPlatforms; const ACpu, AOs,
  ACompiler: string);
var
  Index, Place: Integer;
begin
  if PlatformIndex(APlatforms, ACpu, AOs) >= 0 then
    Exit;
  Place := 0;
  while (Place <= High(APlatforms)) and (RankOf(APlatforms[Place].Cpu,
    APlatforms[Place].Os) <= RankOf(ACpu, AOs)) do
    Inc(Place);
  SetLength(APlatforms, Length(APlatforms) + 1);
  for Index := High(APlatforms) downto Place + 1 do
    APlatforms[Index] := APlatforms[Index - 1];
  APlatforms[Place].Cpu := ACpu;
  APlatforms[Place].Os := AOs;
  APlatforms[Place].Compiler := ACompiler;
end;

function HasProcessor(const AFolders: array of string;
  const ACpu: string): Boolean;
var
  Folder: string;
  Index: Integer;
begin
  Result := False;
  for Index := 0 to High(ProcessorCompilers) do
    if ProcessorCompilers[Index].Cpu = ACpu then
      for Folder in AFolders do
        if FileExists(Folder + ProcessorCompilers[Index].Own +
          ProgramEnding) or FileExists(Folder +
          ProcessorCompilers[Index].Cross + ProgramEnding) then
          Exit(True);
end;

function VersionFolders(const AFolder: string): TStringArray;
var
  Found: TSearchRec;
begin
  Result := nil;
  if FindFirst(AFolder + '*', faDirectory, Found) <> 0 then
    Exit;
  try
    repeat
      if (Found.Attr and faDirectory <> 0) and (Found.Name <> '') and
        (Found.Name[1] in ['0'..'9']) then
        Result := Concat(Result, [AFolder + Found.Name + PathDelim]);
    until FindNext(Found) <> 0;
  finally
    SysUtils.FindClose(Found);
  end;
end;

function FindPlatforms(const ACompilers: array of string): TTyPlatforms;
var
  Compiler, Folder, Root: string;
  Index: Integer;
  Roots: TStringArray;
begin
  Result := nil;
  for Compiler in ACompilers do
  begin
    if not FileExists(Compiler) then
      Continue;
    Folder := ExtractFilePath(ExpandFileName(Compiler));
    Roots := Concat([ExpandFileName(Folder + '..' + PathDelim + '..') +
      PathDelim, Folder], VersionFolders(ExpandFileName(Folder + '..' +
      PathDelim + 'lib' + PathDelim + 'fpc') + PathDelim));
    for Root in Roots do
      if DirectoryExists(Root + 'units') then
        for Index := 0 to High(KnownPlatforms) do
          if FileExists(Root + 'units' + PathDelim +
            KnownPlatforms[Index].Cpu + '-' + KnownPlatforms[Index].Os +
            PathDelim + 'rtl' + PathDelim + 'system.ppu') and
            HasProcessor([Folder, Root], KnownPlatforms[Index].Cpu) then
            AddPlatform(Result, KnownPlatforms[Index].Cpu,
              KnownPlatforms[Index].Os, Compiler);
  end;
end;

function WithOwnPlatform(const APlatforms: TTyPlatforms; const ACompiler,
  ACpu, AOs: string): TTyPlatforms;
begin
  Result := Copy(APlatforms);
  if (ACpu <> '') and (AOs <> '') then
    AddPlatform(Result, ACpu, AOs, ACompiler);
end;

procedure CollectHosts(const AFolder: string; var AFound: TStringArray);
var
  Host: TSearchRec;
begin
  if FindFirst(AFolder + 'bin' + PathDelim + '*', faDirectory, Host) <> 0 then
    Exit;
  try
    repeat
      if (Host.Attr and faDirectory <> 0) and (Pos('-', Host.Name) > 0) and
        FileExists(AFolder + 'bin' + PathDelim + Host.Name + PathDelim +
        'fpc' + ProgramEnding) then
        AFound := Concat(AFound, [AFolder + 'bin' + PathDelim + Host.Name +
          PathDelim + 'fpc' + ProgramEnding]);
    until FindNext(Host) <> 0;
  finally
    SysUtils.FindClose(Host);
  end;
end;

function CompilersIn(const AFolders: array of string): TStringArray;
var
  Base, Folder, Version: string;
begin
  Result := nil;
  for Folder in AFolders do
  begin
    Base := IncludeTrailingPathDelimiter(Folder) + 'fpc' + PathDelim;
    if not DirectoryExists(Base) then
      Continue;
    CollectHosts(Base, Result);
    for Version in VersionFolders(Base) do
      CollectHosts(Version, Result);
  end;
end;

function CompilersNear(const AFolder: string): TStringArray;
var
  Folder: string;
begin
  Folder := IncludeTrailingPathDelimiter(ExpandFileName(AFolder));
  if FileExists(Folder + 'fpc' + ProgramEnding) then
    Exit([Folder + 'fpc' + ProgramEnding]);
  Result := nil;
  CollectHosts(Folder, Result);
  if Result = nil then
    Result := CompilersIn([Folder]);
end;

function UsualCompilerFolders: TStringArray;
const
  Names: array[0..2] of string = ('fpcupdeluxe', 'lazarus', 'FreePascal');
var
  Given, Name: string;
  {$IFDEF WINDOWS}
  Drive: Char;
  {$ENDIF}
begin
  Given := SysUtils.GetEnvironmentVariable(CompilersVariable);
  if Given <> '' then
    Exit(Given.Split([PathSeparator], TStringSplitOptions.ExcludeEmpty));
  Result := nil;
  for Name in Names do
    Result := Concat(Result, [IncludeTrailingPathDelimiter(GetUserDir) +
      Name]);
  {$IFDEF WINDOWS}
  for Drive := 'C' to 'Z' do
    if GetDriveType(PChar(Drive + ':\')) = DRIVE_FIXED then
      for Name in Names do
        Result := Concat(Result, [Drive + ':\' + Name]);
  {$ENDIF}
end;

function FillBuildMacros(const AText, AMode, ACpu, AOs: string): string;
var
  WidgetSet: string;
begin
  WidgetSet := 'gtk2';
  if IsWindowsOs(AOs) then
    WidgetSet := 'win32'
  else if IsAppleOs(AOs) then
    WidgetSet := 'cocoa';
  Result := AText;
  Result := StringReplace(Result, '$(BuildMode)', AMode,
    [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '$(TargetCPU)', ACpu,
    [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '$(TargetOS)', AOs,
    [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '$(LCLWidgetType)', WidgetSet,
    [rfReplaceAll, rfIgnoreCase]);
end;

function ProgramFileName(const AName, AOs: string;
  ALibrary: Boolean): string;
var
  Ending, Name: string;
begin
  Name := ExtractFileName(AName);
  if Name = '' then
    Exit(AName);
  Ending := '';
  if IsWindowsOs(AOs) then
  begin
    Ending := '.exe';
    if ALibrary then
      Ending := '.dll';
  end
  else if ALibrary then
  begin
    Ending := '.so';
    if IsAppleOs(AOs) then
      Ending := '.dylib';
  end;
  if (Ending <> '') and not SameText(ExtractFileExt(Name), Ending) then
    Name := Name + Ending;
  if ALibrary and not IsWindowsOs(AOs) and
    not SameText(Copy(Name, 1, 3), 'lib') then
    Name := 'lib' + LowerCase(Name);
  Result := ExtractFilePath(AName) + Name;
end;

function RunsHere(const ACpu, AOs: string): Boolean;
const
  HostCpu = {$I %FPCTARGETCPU%};
  HostOs = {$I %FPCTARGETOS%};
begin
  Result := SameText(ACpu, HostCpu) and SameText(AOs, HostOs);
  if not Result and IsWindowsOs(HostOs) then
    Result := SameText(ACpu, 'i386') and SameText(AOs, 'win32');
end;

end.
