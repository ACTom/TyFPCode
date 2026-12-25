unit tyfpcode.term.shells;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.term.session;

type
  TTyShellSource = class
  public
    function HasFile(const APath: string): Boolean; virtual;
    function HasPrograms(const AFolder: string): Boolean; virtual;
    function Variable(const AName: string): string; virtual;
    function OnPath(const AName: string): string; virtual;
    function WslDistributions(out APreferred: string): TStringArray;
      virtual;
    function GitFolder: string; virtual;
    function Msys2Folders: TStringArray; virtual;
  end;

function DetectShells(ASource: TTyShellSource): TTyShellProfileArray;
function DetectShells: TTyShellProfileArray;
function ShellNamed(const AShells: TTyShellProfileArray;
  const AName: string): TTyShellProfile;

resourcestring
  ShellPowerShell = 'PowerShell';
  ShellWindowsPowerShell = 'Windows PowerShell';
  ShellCommandPrompt = 'Command Prompt';
  ShellGitBash = 'Git Bash';
  ShellWslFormat = '%s (WSL)';
  ShellMsys2Format = 'MSYS2 %s';

implementation

{$IFDEF WINDOWS}
uses
  Registry;
{$ENDIF}

const
  PowerShellIcon = 'chevrons-right';
  PromptIcon = 'square-terminal';
  LinuxIcon = 'server';
  BashIcon = 'dollar-sign';
  WslHelpers = ' docker-desktop docker-desktop-data rancher-desktop ' +
    'rancher-desktop-data podman-machine-default ';
  Msys2Environments: array[0..4] of string = ('ucrt64', 'mingw64',
    'clang64', 'clangarm64', 'mingw32');
  LxssKey = 'Software\Microsoft\Windows\CurrentVersion\Lxss';
  UninstallKey = 'Software\Microsoft\Windows\CurrentVersion\Uninstall';

function TTyShellSource.HasFile(const APath: string): Boolean;
begin
  Result := (APath <> '') and FileExists(APath);
end;

function TTyShellSource.HasPrograms(const AFolder: string): Boolean;
var
  Found: TSearchRec;
begin
  Result := FindFirst(IncludeTrailingPathDelimiter(AFolder) + '*.exe',
    faAnyFile, Found) = 0;
  if Result then
    FindClose(Found);
end;

function TTyShellSource.Variable(const AName: string): string;
begin
  Result := SysUtils.GetEnvironmentVariable(AName);
end;

function TTyShellSource.OnPath(const AName: string): string;
begin
  Result := FileSearch(AName, Variable('PATH'));
end;

{$IFDEF WINDOWS}
function TTyShellSource.WslDistributions(
  out APreferred: string): TStringArray;
var
  Key, Preferred: string;
  Keys: TStringList;
  Lxss: TRegistry;
begin
  Result := nil;
  APreferred := '';
  Keys := TStringList.Create;
  Lxss := TRegistry.Create(KEY_READ);
  try
    Lxss.RootKey := HKEY_CURRENT_USER;
    if not Lxss.OpenKeyReadOnly(LxssKey) then
      Exit;
    Preferred := '';
    if Lxss.ValueExists('DefaultDistribution') then
      Preferred := Lxss.ReadString('DefaultDistribution');
    Lxss.GetKeyNames(Keys);
    Lxss.CloseKey;
    for Key in Keys do
      if Lxss.OpenKeyReadOnly(LxssKey + '\' + Key) then
      begin
        if Lxss.ValueExists('DistributionName') then
        begin
          Result := Concat(Result, [Lxss.ReadString('DistributionName')]);
          if SameText(Key, Preferred) then
            APreferred := Result[High(Result)];
        end;
        Lxss.CloseKey;
      end;
  finally
    Lxss.Free;
    Keys.Free;
  end;
end;

function RegistryText(ARoot: HKEY; const AKey, AName: string): string;
var
  Reader: TRegistry;
begin
  Result := '';
  Reader := TRegistry.Create(KEY_READ);
  try
    Reader.RootKey := ARoot;
    if Reader.OpenKeyReadOnly(AKey) and Reader.ValueExists(AName) then
      Result := Reader.ReadString(AName);
  finally
    Reader.Free;
  end;
end;

function TTyShellSource.GitFolder: string;
begin
  Result := RegistryText(HKEY_LOCAL_MACHINE, 'SOFTWARE\GitForWindows',
    'InstallPath');
  if Result = '' then
    Result := RegistryText(HKEY_CURRENT_USER, 'SOFTWARE\GitForWindows',
      'InstallPath');
  if Result = '' then
    Result := ExtractFileDir(ExtractFileDir(OnPath('git.exe')));
end;

function TTyShellSource.Msys2Folders: TStringArray;
var
  Key: string;
  Keys: TStringList;
  Reader: TRegistry;
begin
  Result := nil;
  Keys := TStringList.Create;
  Reader := TRegistry.Create(KEY_READ);
  try
    Reader.RootKey := HKEY_CURRENT_USER;
    if Reader.OpenKeyReadOnly(UninstallKey) then
    begin
      Reader.GetKeyNames(Keys);
      Reader.CloseKey;
    end;
    for Key in Keys do
      if Reader.OpenKeyReadOnly(UninstallKey + '\' + Key) then
      begin
        if Reader.ValueExists('DisplayName') and
          (Pos('MSYS2', Reader.ReadString('DisplayName')) = 1) and
          Reader.ValueExists('InstallLocation') then
          Result := Concat(Result,
            [Reader.ReadString('InstallLocation')]);
        Reader.CloseKey;
      end;
  finally
    Reader.Free;
    Keys.Free;
  end;
  Result := Concat(Result, ['C:\msys64', 'D:\msys64', 'C:\tools\msys64']);
end;
{$ELSE}
function TTyShellSource.WslDistributions(
  out APreferred: string): TStringArray;
begin
  APreferred := '';
  Result := nil;
end;

function TTyShellSource.GitFolder: string;
begin
  Result := '';
end;

function TTyShellSource.Msys2Folders: TStringArray;
begin
  Result := nil;
end;
{$ENDIF}

procedure Add(var AShells: TTyShellProfileArray; const AName, AExecutable,
  AIcon: string; const AArguments: array of string);
var
  Index: Integer;
  Shell: TTyShellProfile;
begin
  Shell := Default(TTyShellProfile);
  Shell.Name := AName;
  Shell.Executable := AExecutable;
  Shell.Icon := AIcon;
  Shell.AllocatesConsoleWindow := True;
  SetLength(Shell.Arguments, Length(AArguments));
  for Index := 0 to High(AArguments) do
    Shell.Arguments[Index] := AArguments[Index];
  Insert(Shell, AShells, Length(AShells));
end;

function DetectShells(ASource: TTyShellSource): TTyShellProfileArray;
var
  Command, Environment, Folder, Name, Path, Preferred, System_: string;
  Distributions: TStringArray;

  procedure AddDistribution(const ADistribution: string);
  begin
    if Pos(' ' + LowerCase(ADistribution) + ' ', WslHelpers) = 0 then
      Add(Result, Format(ShellWslFormat, [ADistribution]), Path, LinuxIcon,
        ['-d', ADistribution]);
  end;

  procedure AddMsys2(const AEnvironment: string);
  begin
    Add(Result, Format(ShellMsys2Format, [UpperCase(AEnvironment)]),
      Command, BashIcon, ['/c', Path, '-defterm', '-here', '-no-start',
      '-' + AEnvironment]);
  end;

begin
  Result := nil;
  System_ := IncludeTrailingPathDelimiter(ASource.Variable('SystemRoot')) +
    'System32' + PathDelim;
  Path := IncludeTrailingPathDelimiter(ASource.Variable('ProgramFiles')) +
    'PowerShell' + PathDelim + '7' + PathDelim + 'pwsh.exe';
  if not ASource.HasFile(Path) then
    Path := ASource.OnPath('pwsh.exe');
  if Path <> '' then
    Add(Result, ShellPowerShell, Path, PowerShellIcon, ['-NoLogo']);
  Path := System_ + 'WindowsPowerShell' + PathDelim + 'v1.0' + PathDelim +
    'powershell.exe';
  if ASource.HasFile(Path) then
    Add(Result, ShellWindowsPowerShell, Path, PowerShellIcon, ['-NoLogo']);
  Command := ASource.Variable('ComSpec');
  if not ASource.HasFile(Command) then
    Command := System_ + 'cmd.exe';
  if ASource.HasFile(Command) then
    Add(Result, ShellCommandPrompt, Command, PromptIcon, []);
  Path := IncludeTrailingPathDelimiter(ASource.GitFolder) + 'bin' +
    PathDelim + 'bash.exe';
  if ASource.HasFile(Path) then
    Add(Result, ShellGitBash, Path, BashIcon, ['--login', '-i']);
  for Folder in ASource.Msys2Folders do
  begin
    Path := IncludeTrailingPathDelimiter(Folder) + 'msys2_shell.cmd';
    if not ASource.HasFile(Path) then
      Continue;
    for Environment in Msys2Environments do
      if ASource.HasPrograms(IncludeTrailingPathDelimiter(Folder) +
        Environment + PathDelim + 'bin') then
        AddMsys2(Environment);
    AddMsys2('msys');
    Break;
  end;
  Path := System_ + 'wsl.exe';
  if not ASource.HasFile(Path) then
    Exit;
  Distributions := ASource.WslDistributions(Preferred);
  if Preferred <> '' then
    AddDistribution(Preferred);
  for Name in Distributions do
    if not SameText(Name, Preferred) then
      AddDistribution(Name);
end;

function DetectShells: TTyShellProfileArray;
var
  Source: TTyShellSource;
begin
  Source := TTyShellSource.Create;
  try
    Result := DetectShells(Source);
  finally
    Source.Free;
  end;
end;

function ShellNamed(const AShells: TTyShellProfileArray;
  const AName: string): TTyShellProfile;
var
  Name: string;
begin
  for Result in AShells do
    if Result.Name = AName then
      Exit;
  Name := AName;
  if SameText(Name, TerminalProfileCmd) then
    Name := ShellCommandPrompt
  else if SameText(Name, TerminalProfilePowerShell) then
    Name := ShellWindowsPowerShell;
  for Result in AShells do
    if SameText(Result.Name, Name) then
      Exit;
  if AShells = nil then
    Result := Default(TTyShellProfile)
  else
    Result := AShells[0];
end;

end.
