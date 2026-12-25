unit test_shells;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.term.session,
  tyfpcode.term.shells;

type
  TFakeMachine = class(TTyShellSource)
  public
    Files: TStringArray;
    Distributions: TStringArray;
    Preferred: string;
    Git: string;
    Msys2: TStringArray;
    function HasFile(const APath: string): Boolean; override;
    function HasPrograms(const AFolder: string): Boolean; override;
    function Variable(const AName: string): string; override;
    function OnPath(const AName: string): string; override;
    function WslDistributions(out APreferred: string): TStringArray;
      override;
    function GitFolder: string; override;
    function Msys2Folders: TStringArray; override;
  end;

  TShellTests = class(TTestCase)
  private
    FMachine: TFakeMachine;
    function Names: string;
    function Line(const AName: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnyWindowsHasTwo;
    procedure ThePowerShellOfOnesOwnComesFirst;
    procedure EachDistributionIsAShell;
    procedure HelpersOfDockerAreNoShells;
    procedure Msys2OffersTheEnvironmentsThatAreInstalled;
    procedure GitBringsItsBash;
    procedure AnOldChoiceIsStillFound;
    procedure AnUnknownChoiceIsTheFirst;
    procedure ThisMachineIsReadWithoutStartingAnything;
  end;

implementation

function Has(const AList: TStringArray; const AText: string): Boolean;
var
  Each: string;
begin
  for Each in AList do
    if SameText(Each, AText) then
      Exit(True);
  Result := False;
end;

function TFakeMachine.HasFile(const APath: string): Boolean;
begin
  Result := Has(Files, APath);
end;

function TFakeMachine.HasPrograms(const AFolder: string): Boolean;
begin
  Result := Has(Files, ExcludeTrailingPathDelimiter(AFolder));
end;

function TFakeMachine.Variable(const AName: string): string;
begin
  Result := '';
  case AName of
    'ComSpec': Result := 'C:\Windows\System32\cmd.exe';
    'SystemRoot': Result := 'C:\Windows';
    'ProgramFiles': Result := 'C:\Program Files';
  end;
end;

function TFakeMachine.OnPath(const AName: string): string;
begin
  Result := '';
end;

function TFakeMachine.WslDistributions(out APreferred: string): TStringArray;
begin
  APreferred := Preferred;
  Result := Distributions;
end;

function TFakeMachine.GitFolder: string;
begin
  Result := Git;
end;

function TFakeMachine.Msys2Folders: TStringArray;
begin
  Result := Msys2;
end;

procedure TShellTests.SetUp;
begin
  inherited SetUp;
  FMachine := TFakeMachine.Create;
  FMachine.Files := ['C:\Windows\System32\cmd.exe', 'C:\Windows\System32\' +
    'WindowsPowerShell\v1.0\powershell.exe'];
end;

procedure TShellTests.TearDown;
begin
  FreeAndNil(FMachine);
  inherited TearDown;
end;

function TShellTests.Names: string;
var
  Profile: TTyShellProfile;
begin
  Result := '';
  for Profile in DetectShells(FMachine) do
    Result := Result + Profile.Name + '|';
end;

function TShellTests.Line(const AName: string): string;
var
  Profile: TTyShellProfile;
begin
  Result := '';
  for Profile in DetectShells(FMachine) do
    if Profile.Name = AName then
      Exit(Profile.Executable + ' ' + string.Join(' ', Profile.Arguments));
end;

procedure TShellTests.AnyWindowsHasTwo;
begin
  AssertEquals('Windows PowerShell|Command Prompt|', Names);
  AssertEquals('C:\Windows\System32\cmd.exe ', Line('Command Prompt'));
end;

procedure TShellTests.ThePowerShellOfOnesOwnComesFirst;
begin
  FMachine.Files := Concat(FMachine.Files,
    ['C:\Program Files\PowerShell\7\pwsh.exe']);
  AssertEquals('PowerShell|Windows PowerShell|Command Prompt|', Names);
end;

procedure TShellTests.EachDistributionIsAShell;
begin
  FMachine.Files := Concat(FMachine.Files, ['C:\Windows\System32\wsl.exe']);
  FMachine.Distributions := ['Debian', 'Ubuntu-26.04'];
  FMachine.Preferred := 'Ubuntu-26.04';
  AssertEquals('the preferred one first',
    'Windows PowerShell|Command Prompt|Ubuntu-26.04 (WSL)|Debian (WSL)|',
    Names);
  AssertEquals('C:\Windows\System32\wsl.exe -d Debian',
    Line('Debian (WSL)'));
end;

procedure TShellTests.HelpersOfDockerAreNoShells;
begin
  FMachine.Files := Concat(FMachine.Files, ['C:\Windows\System32\wsl.exe']);
  FMachine.Distributions := ['docker-desktop', 'docker-desktop-data'];
  AssertEquals('Windows PowerShell|Command Prompt|', Names);
end;

procedure TShellTests.Msys2OffersTheEnvironmentsThatAreInstalled;
begin
  FMachine.Msys2 := ['C:\msys64'];
  FMachine.Files := Concat(FMachine.Files, ['C:\msys64\msys2_shell.cmd',
    'C:\msys64\ucrt64\bin', 'C:\msys64\clang64\bin']);
  AssertEquals('Windows PowerShell|Command Prompt|MSYS2 UCRT64|' +
    'MSYS2 CLANG64|MSYS2 MSYS|', Names);
  AssertEquals('it starts in the folder of the project and in this window',
    'C:\Windows\System32\cmd.exe /c C:\msys64\msys2_shell.cmd -defterm ' +
    '-here -no-start -ucrt64', Line('MSYS2 UCRT64'));
end;

procedure TShellTests.GitBringsItsBash;
begin
  FMachine.Git := 'C:\Program Files\Git';
  FMachine.Files := Concat(FMachine.Files,
    ['C:\Program Files\Git\bin\bash.exe']);
  AssertEquals('Windows PowerShell|Command Prompt|Git Bash|', Names);
  AssertEquals('C:\Program Files\Git\bin\bash.exe --login -i',
    Line('Git Bash'));
end;

procedure TShellTests.AnOldChoiceIsStillFound;
begin
  AssertEquals('Command Prompt', ShellNamed(DetectShells(FMachine),
    'cmd').Name);
  AssertEquals('Windows PowerShell', ShellNamed(DetectShells(FMachine),
    'powershell').Name);
end;

procedure TShellTests.AnUnknownChoiceIsTheFirst;
begin
  FMachine.Files := Concat(FMachine.Files,
    ['C:\Program Files\PowerShell\7\pwsh.exe']);
  AssertEquals('the new one is meant by its own name', 'PowerShell',
    ShellNamed(DetectShells(FMachine), 'PowerShell').Name);
  AssertEquals('and the old one by the old word', 'Windows PowerShell',
    ShellNamed(DetectShells(FMachine), 'powershell').Name);
  SetLength(FMachine.Files, 2);
  AssertEquals('Windows PowerShell', ShellNamed(DetectShells(FMachine),
    'zsh').Name);
end;

procedure TShellTests.ThisMachineIsReadWithoutStartingAnything;
var
  Machine: TTyShellSource;
  Profile: TTyShellProfile;
  Since: QWord;
begin
  Machine := TTyShellSource.Create;
  try
    Since := GetTickCount64;
    for Profile in DetectShells(Machine) do
      AssertTrue(Profile.Name + ' exists: ' + Profile.Executable,
        FileExists(Profile.Executable));
    AssertTrue('no program is asked', GetTickCount64 - Since < 200);
  finally
    Machine.Free;
  end;
end;

initialization
  RegisterTest(TShellTests);
end.
