unit tyfpcode.term.session;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

const
  TerminalDefaultCols = 80;
  TerminalDefaultRows = 24;
  TerminalDefaultScrollbackBytes = SizeUInt(128 * 1024);
  TerminalProfileCmd = 'cmd';
  TerminalProfilePowerShell = 'powershell';
  TerminalProfileAutomation = 'automation';
  TerminalPipeProviderKind = 'pipe-console';
  TerminalConPtyProviderKind = 'conpty';
  TerminalPipeSessionLabel = 'non-PTY console session';
  TerminalPtyRefusedText =
    'TyFPCode refuses the terminal session because this target has no ' +
    'PTY provider; the pipe-backed console never claims to be a terminal ' +
    'emulator.';

type
  TTyShellProfile = record
    Name: string;
    Executable: string;
    AllocatesConsoleWindow: Boolean;
  end;

  TTyShellProfileArray = array of TTyShellProfile;

  TTyShellProfiles = class
  public
    class function AutomationProfile(
      const AExecutable: string): TTyShellProfile;
    class function Detect: TTyShellProfileArray;
    class function FindByName(const AProfiles: TTyShellProfileArray;
      const AName: string): Integer;
    class function IsUnsafeWritable(
      const AExecutable: string): Boolean;
  end;

  ITyTerminalProvider = interface
    function ProviderKind: string;
    function IsTerminalEmulator: Boolean;
    function SessionLabel: string;
    function IsRunning: Boolean;
    function TryGetExitCode(out AExitCode: Integer): Boolean;
    function TryStart(const AExecutable: string;
      const AArguments: TProcessArguments;
      const AWorkingDirectory: string; ACols, ARows: Integer;
      ARequirePty: Boolean; out AError: string): Boolean;
    procedure Resize(ACols, ARows: Integer);
    procedure WriteInput(const AData: UTF8String);
    function DrainOutput: UTF8String;
    procedure Stop;
  end;

  TTyPipeConsoleProvider = class(TInterfacedObject, ITyTerminalProvider)
  private
    FCols: Integer;
    FExitCode: Integer;
    FHasExitCode: Boolean;
    FOutput: UTF8String;
    FRows: Integer;
    FSession: TTyProcessTreeSession;
    FStarted: Boolean;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure RestartOwnedSession;
  public
    constructor Create;
    destructor Destroy; override;
    function ProviderKind: string;
    function IsTerminalEmulator: Boolean;
    function SessionLabel: string;
    function IsRunning: Boolean;
    function OwnsProcessTree: Boolean;
    function TryGetExitCode(out AExitCode: Integer): Boolean;
    function TryStart(const AExecutable: string;
      const AArguments: TProcessArguments;
      const AWorkingDirectory: string; ACols, ARows: Integer;
      ARequirePty: Boolean; out AError: string): Boolean;
    procedure Resize(ACols, ARows: Integer);
    procedure WriteInput(const AData: UTF8String);
    function DrainOutput: UTF8String;
    procedure Stop;
  end;

  TTyConPtyProvider = class(TInterfacedObject, ITyTerminalProvider)
  private
    FApiClose: Pointer;
    FApiCreate: Pointer;
    FApiDelete: Pointer;
    FApiInitList: Pointer;
    FApiResize: Pointer;
    FApiSpawn: Pointer;
    FApiUpdate: Pointer;
    FAttributeList: Pointer;
    FChildProcess: THandle;
    FCols: Integer;
    FConsole: THandle;
    FExitCode: Integer;
    FHasExitCode: Boolean;
    FInputRead: THandle;
    FInputWrite: THandle;
    FOutput: UTF8String;
    FOutputRead: THandle;
    FOutputWrite: THandle;
    FProcessActive: Boolean;
    FRows: Integer;
    FStarted: Boolean;
    procedure CloseHandleValue(var AHandle: THandle);
    procedure CleanupAfterFailedStart;
    procedure DrainPipeIntoOutput;
    function LoadApi(out AMissingName: string): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function ProviderKind: string;
    function IsTerminalEmulator: Boolean;
    function SessionLabel: string;
    function IsRunning: Boolean;
    function TryGetExitCode(out AExitCode: Integer): Boolean;
    function TryStart(const AExecutable: string;
      const AArguments: TProcessArguments;
      const AWorkingDirectory: string; ACols, ARows: Integer;
      ARequirePty: Boolean; out AError: string): Boolean;
    procedure Resize(ACols, ARows: Integer);
    procedure WriteInput(const AData: UTF8String);
    function DrainOutput: UTF8String;
    procedure Stop;
  end;

  TTyTerminalSession = class
  private
    FCols: Integer;
    FExitCode: Integer;
    FHasExitCode: Boolean;
    FHasOpened: Boolean;
    FId: string;
    FInputQueue: UTF8String;
    FIsOpen: Boolean;
    FProfile: TTyShellProfile;
    FProvider: ITyTerminalProvider;
    FRows: Integer;
    FScrollbackLimit: SizeUInt;
    FTranscript: UTF8String;
    FTruncated: Boolean;
    FWorkingDirectory: string;
    procedure AppendTranscript(const AText: UTF8String);
    procedure FlushInputQueue;
    function GetExitCode: Integer;
    function GetHasExitCode: Boolean;
    function GetIsRunning: Boolean;
    function GetPendingInputBytes: Integer;
    function GetSessionLabel: string;
    function GetShellProfileName: string;
    function NormalizedSize(AValue, ADefault: Integer): Integer;
  public
    constructor Create(const AId, AWorkingDirectory: string;
      const AProfile: TTyShellProfile; ACols, ARows: Integer;
      AScrollbackLimit: SizeUInt;
      const AProvider: ITyTerminalProvider);
    destructor Destroy; override;
    function Open(out AError: string): Boolean; overload;
    function Open(ARequirePty: Boolean; out AError: string): Boolean;
      overload;
    procedure Close;
    procedure Poll;
    procedure Resize(ACols, ARows: Integer);
    function TryGetExitCode(out AExitCode: Integer): Boolean;
    procedure WriteInput(const AText: UTF8String);
    property Cols: Integer read FCols;
    property ExitCode: Integer read GetExitCode;
    property HasExitCode: Boolean read GetHasExitCode;
    property HasOpened: Boolean read FHasOpened;
    property Id: string read FId;
    property IsOpen: Boolean read FIsOpen;
    property IsRunning: Boolean read GetIsRunning;
    property PendingInputBytes: Integer read GetPendingInputBytes;
    property Rows: Integer read FRows;
    property ScrollbackLimit: SizeUInt read FScrollbackLimit;
    property SessionLabel: string read GetSessionLabel;
    property ShellProfileName: string read GetShellProfileName;
    property Transcript: UTF8String read FTranscript;
    property Truncated: Boolean read FTruncated;
    property WorkingDirectory: string read FWorkingDirectory;
  end;

implementation

{$IFDEF WINDOWS}
uses
  Windows;
{$ENDIF}

{$IFDEF WINDOWS}
const
  ConPtyProcThreadAttributePseudoConsole = PtrUInt($20016);
  ConPtyStopWaitMs = DWORD(200);
  ConPtyStopKillWaitMs = DWORD(500);
  ConPtyReadChunkBytes = DWORD(65536);

type
  TConPtyStartupInfoEx = record
    StartupInfo: TStartupInfoW;
    AttributeList: Pointer;
  end;

  TConPtyCreateFunc = function(Size: DWORD;
    InputHandle: THandle; OutputHandle: THandle; Flags: DWORD;
    var ConsoleHandle: THandle): HRESULT; stdcall;
  TConPtyResizeFunc = function(ConsoleHandle: THandle;
    Size: DWORD): HRESULT; stdcall;
  TConPtyCloseProc = procedure(ConsoleHandle: THandle); stdcall;
  TConPtyInitListFunc = function(AttributeList: Pointer;
    AttributeCount: DWORD; Flags: DWORD;
    var Size: SizeUInt): BOOL; stdcall;
  TConPtyUpdateFunc = function(AttributeList: Pointer; Flags: DWORD;
    Attribute: PtrUInt; Value: Pointer; Size: SizeUInt;
    PreviousValue: Pointer; ReturnSize: Pointer): BOOL; stdcall;
  TConPtyDeleteListProc = procedure(AttributeList: Pointer); stdcall;
  TConPtySpawnFunc = function(ApplicationName: PWideChar;
    CommandLine: PWideChar; ProcessAttributes: Pointer;
    ThreadAttributes: Pointer; InheritHandles: BOOL;
    CreationFlags: DWORD; Environment: Pointer;
    CurrentDirectory: PWideChar; StartupInfo: Pointer;
    var ProcessInformation: TProcessInformation): BOOL; stdcall;

function LoadConPtyAddress(Kernel: HMODULE; const AName: string;
  out AAddress: Pointer): Boolean;
begin
  AAddress := GetProcAddress(Kernel, PChar(AName));
  Result := Assigned(AAddress);
end;
{$ENDIF}

function QuotedConPtyArgument(const AValue: string): string;
begin
  if (AValue <> '') and (Pos(' ', AValue) = 0) and
    (Pos('"', AValue) = 0) and (Pos(#9, AValue) = 0) then
    Exit(AValue);
  Result := '"' + StringReplace(AValue, '"', '""', [rfReplaceAll]) +
    '"';
end;

function BuiltConPtyCommandLine(const AExecutable: string;
  const AArguments: TProcessArguments): AnsiString;
var
  I: Integer;
begin
  Result := AnsiString(QuotedConPtyArgument(AExecutable));
  for I := 0 to High(AArguments) do
    Result := Result + ' ' +
      AnsiString(QuotedConPtyArgument(AArguments[I]));
end;

class function TTyShellProfiles.IsUnsafeWritable(
  const AExecutable: string): Boolean;
var
  ExecutablePath, TempPath: string;
begin
  ExecutablePath := ExpandFileName(AExecutable);
  TempPath := IncludeTrailingPathDelimiter(ExpandFileName(GetTempDir));
  Result := (ExecutablePath <> '') and
    (AnsiCompareText(Copy(ExecutablePath, 1, Length(TempPath)),
      TempPath) = 0);
end;

function UnquotedPathEntry(const AEntry: string): string;
begin
  Result := Trim(AEntry);
  if (Length(Result) >= 2) and (Result[1] = '"') and
    (Result[Length(Result)] = '"') then
    Result := Copy(Result, 2, Length(Result) - 2);
end;

function FindShellOnPath(const ABaseName: string): string;
var
  Candidate, Entry: string;
  Entries: TStringList;
  I: Integer;
begin
  Result := '';
  Entries := TStringList.Create;
  try
    Entries.StrictDelimiter := True;
    Entries.Delimiter := PathSeparator;
    Entries.DelimitedText := SysUtils.GetEnvironmentVariable('PATH');
    for I := 0 to Entries.Count - 1 do
    begin
      Entry := UnquotedPathEntry(Entries[I]);
      if Entry = '' then
        Entry := GetCurrentDir;
      Candidate := IncludeTrailingPathDelimiter(Entry) + ABaseName +
        '.exe';
      if FileExists(Candidate) then
        Exit(ExpandFileName(Candidate));
      Candidate := IncludeTrailingPathDelimiter(Entry) + ABaseName;
      if FileExists(Candidate) then
        Exit(ExpandFileName(Candidate));
    end;
  finally
    Entries.Free;
  end;
end;

function CmdShellPath: string;
var
  Candidate: string;
begin
  Candidate := SysUtils.GetEnvironmentVariable('ComSpec');
  if (Candidate <> '') and FileExists(Candidate) then
    Exit(ExpandFileName(Candidate));
  Result := FindShellOnPath('cmd');
end;

function PowerShellShellPath: string;
var
  Candidate: string;
begin
  Candidate := IncludeTrailingPathDelimiter(
    SysUtils.GetEnvironmentVariable('SystemRoot')) + 'System32' + PathDelim +
    'WindowsPowerShell' + PathDelim + 'v1.0' + PathDelim +
    'powershell.exe';
  if FileExists(Candidate) then
    Exit(ExpandFileName(Candidate));
  Result := FindShellOnPath('powershell');
end;

procedure AppendShellProfile(var AProfiles: TTyShellProfileArray;
  const AName, AExecutable: string; AAllocatesConsoleWindow: Boolean);
var
  Index: Integer;
begin
  Index := Length(AProfiles);
  SetLength(AProfiles, Index + 1);
  AProfiles[Index].Name := AName;
  AProfiles[Index].Executable := AExecutable;
  AProfiles[Index].AllocatesConsoleWindow := AAllocatesConsoleWindow;
end;

class function TTyShellProfiles.AutomationProfile(
  const AExecutable: string): TTyShellProfile;
begin
  Result.Name := TerminalProfileAutomation;
  if AExecutable = '' then
    Result.Executable := 'cmd.exe'
  else
    Result.Executable := AExecutable;
  Result.AllocatesConsoleWindow := False;
end;

class function TTyShellProfiles.Detect: TTyShellProfileArray;
var
  CmdPath, PowerShellPath: string;
begin
  SetLength(Result, 0);
  CmdPath := CmdShellPath;
  if CmdPath <> '' then
    AppendShellProfile(Result, TerminalProfileCmd, CmdPath, True);
  PowerShellPath := PowerShellShellPath;
  if PowerShellPath <> '' then
    AppendShellProfile(Result, TerminalProfilePowerShell, PowerShellPath,
      True);
  if CmdPath <> '' then
    AppendShellProfile(Result, TerminalProfileAutomation, CmdPath, False)
  else
    AppendShellProfile(Result, TerminalProfileAutomation, 'cmd.exe',
      False);
end;

class function TTyShellProfiles.FindByName(
  const AProfiles: TTyShellProfileArray; const AName: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(AProfiles) do
    if SameText(AProfiles[I].Name, AName) then
      Exit(I);
  Result := -1;
end;

constructor TTyPipeConsoleProvider.Create;
begin
  inherited Create;
  FCols := TerminalDefaultCols;
  FRows := TerminalDefaultRows;
  FSession := TTyProcessTreeSession.Create;
  FSession.OnChunk := @HandleChunk;
end;

destructor TTyPipeConsoleProvider.Destroy;
begin
  FSession.Free;
  inherited Destroy;
end;

procedure TTyPipeConsoleProvider.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  FOutput := FOutput + AText;
end;

procedure TTyPipeConsoleProvider.RestartOwnedSession;
begin
  FSession.Free;
  FSession := TTyProcessTreeSession.Create;
  FSession.OnChunk := @HandleChunk;
end;

function TTyPipeConsoleProvider.ProviderKind: string;
begin
  Result := TerminalPipeProviderKind;
end;

function TTyPipeConsoleProvider.IsTerminalEmulator: Boolean;
begin
  Result := False;
end;

function TTyPipeConsoleProvider.SessionLabel: string;
begin
  Result := TerminalPipeSessionLabel;
end;

function TTyPipeConsoleProvider.IsRunning: Boolean;
begin
  Result := Assigned(FSession) and FSession.Running;
end;

function TTyPipeConsoleProvider.TryGetExitCode(
  out AExitCode: Integer): Boolean;
begin
  AExitCode := 0;
  if not FStarted then
    Exit(False);
  if FHasExitCode then
  begin
    AExitCode := FExitCode;
    Exit(True);
  end;
  if not Assigned(FSession) then
    Exit(False);
  FSession.Poll;
  if FSession.Running then
    Exit(False);
  FExitCode := FSession.ExitCode;
  FHasExitCode := True;
  AExitCode := FExitCode;
  Result := True;
end;

function TTyPipeConsoleProvider.OwnsProcessTree: Boolean;
begin
  Result := Assigned(FSession) and FSession.JobOwned;
end;

function TTyPipeConsoleProvider.TryStart(const AExecutable: string;
  const AArguments: TProcessArguments; const AWorkingDirectory: string;
  ACols, ARows: Integer; ARequirePty: Boolean;
  out AError: string): Boolean;
var
  Spec: TProcessSpec;
begin
  if ARequirePty then
  begin
    AError := TerminalPtyRefusedText;
    Exit(False);
  end;
  if ACols >= 1 then
    FCols := ACols;
  if ARows >= 1 then
    FRows := ARows;
  if IsRunning then
    RestartOwnedSession;
  Spec.Executable := AExecutable;
  Spec.Arguments := AArguments;
  Spec.WorkingDirectory := AWorkingDirectory;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := True;
  FOutput := '';
  FExitCode := 0;
  FHasExitCode := False;
  try
    FSession.Start(Spec);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit(False);
    end;
  end;
  FStarted := True;
  AError := '';
  Result := True;
end;

procedure TTyPipeConsoleProvider.Resize(ACols, ARows: Integer);
begin
  if ACols >= 1 then
    FCols := ACols;
  if ARows >= 1 then
    FRows := ARows;
end;

procedure TTyPipeConsoleProvider.WriteInput(const AData: UTF8String);
begin
  if AData = '' then
    Exit;
  if not IsRunning then
    Exit;
  try
    FSession.WriteBytes(AData);
  except
    on E: Exception do
      FSession.Poll;
  end;
end;

function TTyPipeConsoleProvider.DrainOutput: UTF8String;
begin
  FSession.Poll;
  Result := FOutput;
  FOutput := '';
end;

procedure TTyPipeConsoleProvider.Stop;
begin
  FSession.RequestStop;
end;

constructor TTyConPtyProvider.Create;
begin
  inherited Create;
  FCols := TerminalDefaultCols;
  FRows := TerminalDefaultRows;
end;

destructor TTyConPtyProvider.Destroy;
begin
  Stop;
  inherited Destroy;
end;

procedure TTyConPtyProvider.CloseHandleValue(var AHandle: THandle);
begin
  {$IFDEF WINDOWS}
  if AHandle <> 0 then
  begin
    CloseHandle(AHandle);
    AHandle := 0;
  end;
  {$ELSE}
  AHandle := 0;
  {$ENDIF}
end;

procedure TTyConPtyProvider.CleanupAfterFailedStart;
{$IFDEF WINDOWS}
var
  CloseProc: TConPtyCloseProc;
  DeleteProc: TConPtyDeleteListProc;
begin
  if FAttributeList <> nil then
  begin
    if FApiDelete <> nil then
    begin
      DeleteProc := TConPtyDeleteListProc(FApiDelete);
      DeleteProc(FAttributeList);
    end;
    FreeMem(FAttributeList);
    FAttributeList := nil;
  end;
  if FConsole <> 0 then
  begin
    if FApiClose <> nil then
    begin
      CloseProc := TConPtyCloseProc(FApiClose);
      CloseProc(FConsole);
    end;
    FConsole := 0;
  end;
  CloseHandleValue(FInputRead);
  CloseHandleValue(FInputWrite);
  CloseHandleValue(FOutputRead);
  CloseHandleValue(FOutputWrite);
  if FChildProcess <> 0 then
  begin
    CloseHandle(FChildProcess);
    FChildProcess := 0;
  end;
  FProcessActive := False;
end;
{$ELSE}
begin
  FAttributeList := nil;
  FConsole := 0;
  FInputRead := 0;
  FInputWrite := 0;
  FOutputRead := 0;
  FOutputWrite := 0;
  FChildProcess := 0;
  FProcessActive := False;
end;
{$ENDIF}

procedure TTyConPtyProvider.DrainPipeIntoOutput;
{$IFDEF WINDOWS}
var
  ActuallyRead: DWORD;
  Available: DWORD;
  Chunk: array[0..65535] of Byte;
  Piece: UTF8String;
begin
  if FOutputRead = 0 then
    Exit;
  while True do
  begin
    Available := 0;
    if not PeekNamedPipe(FOutputRead, nil, 0, nil, @Available,
      nil) then
      Break;
    if Available = 0 then
      Break;
    if Available > ConPtyReadChunkBytes then
      Available := ConPtyReadChunkBytes;
    ActuallyRead := 0;
    if not ReadFile(FOutputRead, Chunk[0], Available, ActuallyRead,
      nil) then
      Break;
    if ActuallyRead = 0 then
      Break;
    SetString(Piece, PAnsiChar(@Chunk[0]), ActuallyRead);
    FOutput := FOutput + Piece;
  end;
end;
{$ELSE}
begin
end;
{$ENDIF}

function TTyConPtyProvider.LoadApi(out AMissingName: string): Boolean;
{$IFDEF WINDOWS}
var
  Kernel: HMODULE;
begin
  FApiCreate := nil;
  FApiResize := nil;
  FApiClose := nil;
  FApiInitList := nil;
  FApiUpdate := nil;
  FApiDelete := nil;
  FApiSpawn := nil;
  Kernel := GetModuleHandle('kernel32');
  if Kernel = 0 then
  begin
    AMissingName := 'kernel32';
    Exit(False);
  end;
  if not LoadConPtyAddress(Kernel, 'CreatePseudoConsole',
    FApiCreate) then
  begin
    AMissingName := 'CreatePseudoConsole';
    Exit(False);
  end;
  if not LoadConPtyAddress(Kernel, 'ResizePseudoConsole',
    FApiResize) then
  begin
    AMissingName := 'ResizePseudoConsole';
    Exit(False);
  end;
  if not LoadConPtyAddress(Kernel, 'ClosePseudoConsole',
    FApiClose) then
  begin
    AMissingName := 'ClosePseudoConsole';
    Exit(False);
  end;
  if not LoadConPtyAddress(Kernel,
    'InitializeProcThreadAttributeList', FApiInitList) then
  begin
    AMissingName := 'InitializeProcThreadAttributeList';
    Exit(False);
  end;
  if not LoadConPtyAddress(Kernel, 'UpdateProcThreadAttribute',
    FApiUpdate) then
  begin
    AMissingName := 'UpdateProcThreadAttribute';
    Exit(False);
  end;
  if not LoadConPtyAddress(Kernel,
    'DeleteProcThreadAttributeList', FApiDelete) then
  begin
    AMissingName := 'DeleteProcThreadAttributeList';
    Exit(False);
  end;
  if not LoadConPtyAddress(Kernel, 'CreateProcessW', FApiSpawn)
    then
  begin
    AMissingName := 'CreateProcessW';
    Exit(False);
  end;
  AMissingName := '';
  Result := True;
end;
{$ELSE}
begin
  AMissingName := 'kernel32';
  Result := False;
end;
{$ENDIF}

function TTyConPtyProvider.ProviderKind: string;
begin
  Result := TerminalConPtyProviderKind;
end;

function TTyConPtyProvider.IsTerminalEmulator: Boolean;
begin
  Result := True;
end;

function TTyConPtyProvider.SessionLabel: string;
begin
  Result := 'ConPTY console session';
end;

function TTyConPtyProvider.IsRunning: Boolean;
{$IFDEF WINDOWS}
var
  ExitCode: DWORD;
begin
  Result := False;
  if not FProcessActive then
    Exit;
  if FChildProcess = 0 then
    Exit;
  if not GetExitCodeProcess(FChildProcess, ExitCode) then
    Exit;
  Result := ExitCode = STILL_ACTIVE;
end;
{$ELSE}
begin
  Result := False;
end;
{$ENDIF}

function TTyConPtyProvider.TryGetExitCode(
  out AExitCode: Integer): Boolean;
{$IFDEF WINDOWS}
var
  Watched: DWORD;
begin
  AExitCode := 0;
  if not FStarted then
    Exit(False);
  if FHasExitCode then
  begin
    AExitCode := FExitCode;
    Exit(True);
  end;
  if not FProcessActive or (FChildProcess = 0) then
    Exit(False);
  if not GetExitCodeProcess(FChildProcess, Watched) then
    Exit(False);
  if Watched = STILL_ACTIVE then
    Exit(False);
  FExitCode := Integer(Watched);
  FHasExitCode := True;
  AExitCode := FExitCode;
  Result := True;
end;
{$ELSE}
begin
  AExitCode := 0;
  Result := False;
end;
{$ENDIF}

function TTyConPtyProvider.TryStart(const AExecutable: string;
  const AArguments: TProcessArguments; const AWorkingDirectory: string;
  ACols, ARows: Integer; ARequirePty: Boolean;
  out AError: string): Boolean;
{$IFDEF WINDOWS}
var
  AttrSize: SizeUInt;
  Cols, Rows: Integer;
  CommandLine: UnicodeString;
  ConsoleResult: HRESULT;
  CreateFunc: TConPtyCreateFunc;
  DeleteProc: TConPtyDeleteListProc;
  InitFunc: TConPtyInitListFunc;
  MissingName: string;
  ProcInfo: TProcessInformation;
  SpawnFunc: TConPtySpawnFunc;
  Spawned: BOOL;
  StartupEx: TConPtyStartupInfoEx;
  UpdateFunc: TConPtyUpdateFunc;
  WorkDir: UnicodeString;
  WorkDirPtr: PWideChar;
begin
  if ACols >= 1 then
    FCols := ACols;
  if ARows >= 1 then
    FRows := ARows;
  if IsRunning then
    Stop;
  CleanupAfterFailedStart;
  FOutput := '';
  if AExecutable = '' then
  begin
    AError := 'Could not start ConPTY without an executable';
    Exit(False);
  end;
  if not LoadApi(MissingName) then
  begin
    AError := 'ConPTY unavailable: ' + MissingName +
      ' not found in kernel32';
    Exit(False);
  end;
  CreateFunc := TConPtyCreateFunc(FApiCreate);
  if not CreatePipe(FInputRead, FInputWrite, nil, 0) then
  begin
    AError := 'Could not create ConPTY input pipe (Win32 ' +
      IntToStr(GetLastError) + ')';
    CleanupAfterFailedStart;
    Exit(False);
  end;
  if not CreatePipe(FOutputRead, FOutputWrite, nil, 0) then
  begin
    AError := 'Could not create ConPTY output pipe (Win32 ' +
      IntToStr(GetLastError) + ')';
    CleanupAfterFailedStart;
    Exit(False);
  end;
  Cols := FCols;
  Rows := FRows;
  if Cols < 1 then
    Cols := TerminalDefaultCols;
  if Rows < 1 then
    Rows := TerminalDefaultRows;
  ConsoleResult := CreateFunc(
    (DWORD(Rows and $FFFF) shl 16) or DWORD(Cols and $FFFF),
    FInputRead, FOutputWrite, 0, FConsole);
  if ConsoleResult <> 0 then
  begin
    AError := 'Could not create pseudo console (HRESULT ' +
      IntToHex(DWORD(ConsoleResult), 8) + ')';
    CleanupAfterFailedStart;
    Exit(False);
  end;
  InitFunc := TConPtyInitListFunc(FApiInitList);
  AttrSize := 0;
  InitFunc(nil, 1, 0, AttrSize);
  GetMem(FAttributeList, AttrSize);
  if not InitFunc(FAttributeList, 1, 0, AttrSize) then
  begin
    AError := 'Could not initialize ConPTY attribute list (Win32 ' +
      IntToStr(GetLastError) + ')';
    CleanupAfterFailedStart;
    Exit(False);
  end;
  UpdateFunc := TConPtyUpdateFunc(FApiUpdate);
  if not UpdateFunc(FAttributeList, 0,
    ConPtyProcThreadAttributePseudoConsole, Pointer(FConsole),
    SizeOf(FConsole), nil, nil) then
  begin
    AError := 'Could not attach ConPTY attribute list (Win32 ' +
      IntToStr(GetLastError) + ')';
    CleanupAfterFailedStart;
    Exit(False);
  end;
  CommandLine := UnicodeString(
    BuiltConPtyCommandLine(AExecutable, AArguments));
  UniqueString(CommandLine);
  if AWorkingDirectory = '' then
    WorkDirPtr := nil
  else
  begin
    WorkDir := UnicodeString(AWorkingDirectory);
    UniqueString(WorkDir);
    WorkDirPtr := PWideChar(WorkDir);
  end;
  FillChar(StartupEx, SizeOf(StartupEx), 0);
  FillChar(ProcInfo, SizeOf(ProcInfo), 0);
  StartupEx.StartupInfo.cb := SizeOf(StartupEx);
  StartupEx.AttributeList := FAttributeList;
  StartupEx.StartupInfo.dwFlags := STARTF_USESTDHANDLES;
  SpawnFunc := TConPtySpawnFunc(FApiSpawn);
  Spawned := SpawnFunc(nil, PWideChar(CommandLine), nil, nil,
    False, EXTENDED_STARTUPINFO_PRESENT, nil, WorkDirPtr,
    @StartupEx, ProcInfo);
  DeleteProc := TConPtyDeleteListProc(FApiDelete);
  DeleteProc(FAttributeList);
  FreeMem(FAttributeList);
  FAttributeList := nil;
  if not Spawned then
  begin
    AError := 'Could not spawn ConPTY child (Win32 ' +
      IntToStr(GetLastError) + ')';
    CleanupAfterFailedStart;
    Exit(False);
  end;
  CloseHandle(ProcInfo.hThread);
  CloseHandleValue(FInputRead);
  CloseHandleValue(FOutputWrite);
  FChildProcess := ProcInfo.hProcess;
  FProcessActive := True;
  FStarted := True;
  FHasExitCode := False;
  FExitCode := 0;
  AError := '';
  Result := True;
end;
{$ELSE}
begin
  if ACols >= 1 then
    FCols := ACols;
  if ARows >= 1 then
    FRows := ARows;
  AError := 'ConPTY unavailable: kernel32 not found on this platform';
  Result := False;
end;
{$ENDIF}

procedure TTyConPtyProvider.Resize(ACols, ARows: Integer);
{$IFDEF WINDOWS}
var
  ResizeFunc: TConPtyResizeFunc;
  Cols, Rows: Integer;
begin
  if ACols >= 1 then
    FCols := ACols;
  if ARows >= 1 then
    FRows := ARows;
  if FConsole = 0 then
    Exit;
  if FApiResize = nil then
    Exit;
  Cols := FCols;
  Rows := FRows;
  ResizeFunc := TConPtyResizeFunc(FApiResize);
  ResizeFunc(FConsole,
    (DWORD(Rows and $FFFF) shl 16) or DWORD(Cols and $FFFF));
end;
{$ELSE}
begin
  if ACols >= 1 then
    FCols := ACols;
  if ARows >= 1 then
    FRows := ARows;
end;
{$ENDIF}

procedure TTyConPtyProvider.WriteInput(const AData: UTF8String);
{$IFDEF WINDOWS}
var
  Accepted: DWORD;
begin
  if AData = '' then
    Exit;
  if not IsRunning then
    Exit;
  if FInputWrite = 0 then
    Exit;
  Accepted := 0;
  WriteFile(FInputWrite, AData[1], DWORD(Length(AData)), Accepted,
    nil);
end;
{$ELSE}
begin
  if AData = '' then
    Exit;
end;
{$ENDIF}

function TTyConPtyProvider.DrainOutput: UTF8String;
begin
  DrainPipeIntoOutput;
  Result := FOutput;
  FOutput := '';
end;

procedure TTyConPtyProvider.Stop;
{$IFDEF WINDOWS}
var
  ExitCode: DWORD;
  Watched: Integer;
begin
  DrainPipeIntoOutput;
  if FInputWrite <> 0 then
  begin
    CloseHandle(FInputWrite);
    FInputWrite := 0;
  end;
  if FProcessActive and (FChildProcess <> 0) then
  begin
    if WaitForSingleObject(FChildProcess, ConPtyStopWaitMs) <>
      WAIT_OBJECT_0 then
    begin
      ExitCode := 0;
      if GetExitCodeProcess(FChildProcess, ExitCode) and
        (ExitCode = STILL_ACTIVE) then
      begin
        TerminateProcess(FChildProcess, 1);
        WaitForSingleObject(FChildProcess, ConPtyStopKillWaitMs);
      end;
    end;
  end;
  if FStarted and not FHasExitCode then
    if TryGetExitCode(Watched) then
      FExitCode := Watched;
  CleanupAfterFailedStart;
end;
{$ELSE}
begin
  FInputRead := 0;
  FInputWrite := 0;
  FOutputRead := 0;
  FOutputWrite := 0;
  FConsole := 0;
  FAttributeList := nil;
  FChildProcess := 0;
  FProcessActive := False;
end;
{$ENDIF}

constructor TTyTerminalSession.Create(const AId, AWorkingDirectory: string;
  const AProfile: TTyShellProfile; ACols, ARows: Integer;
  AScrollbackLimit: SizeUInt; const AProvider: ITyTerminalProvider);
begin
  inherited Create;
  FId := AId;
  FWorkingDirectory := AWorkingDirectory;
  FProfile := AProfile;
  FCols := NormalizedSize(ACols, TerminalDefaultCols);
  FRows := NormalizedSize(ARows, TerminalDefaultRows);
  if AScrollbackLimit = 0 then
    FScrollbackLimit := TerminalDefaultScrollbackBytes
  else
    FScrollbackLimit := AScrollbackLimit;
  FProvider := AProvider;
  if not Assigned(FProvider) then
    FProvider := TTyPipeConsoleProvider.Create;
end;

destructor TTyTerminalSession.Destroy;
begin
  if FIsOpen then
    Close;
  FProvider := nil;
  inherited Destroy;
end;

function TTyTerminalSession.NormalizedSize(AValue,
  ADefault: Integer): Integer;
begin
  if AValue < 1 then
    Result := ADefault
  else
    Result := AValue;
end;

function TTyTerminalSession.GetIsRunning: Boolean;
begin
  Result := FIsOpen and FProvider.IsRunning;
end;

function TTyTerminalSession.GetExitCode: Integer;
begin
  Result := FExitCode;
end;

function TTyTerminalSession.GetHasExitCode: Boolean;
begin
  Result := FHasExitCode;
end;

function TTyTerminalSession.GetPendingInputBytes: Integer;
begin
  Result := Integer(Length(FInputQueue));
end;

function TTyTerminalSession.GetSessionLabel: string;
begin
  Result := FProvider.SessionLabel;
end;

function TTyTerminalSession.GetShellProfileName: string;
begin
  Result := FProfile.Name;
end;

procedure TTyTerminalSession.AppendTranscript(const AText: UTF8String);
var
  Overflow: SizeUInt;
begin
  if AText = '' then
    Exit;
  FTranscript := FTranscript + AText;
  if SizeUInt(Length(FTranscript)) <= FScrollbackLimit then
    Exit;
  FTruncated := True;
  Overflow := SizeUInt(Length(FTranscript)) - FScrollbackLimit;
  Delete(FTranscript, 1, SizeInt(Overflow));
end;

procedure TTyTerminalSession.FlushInputQueue;
begin
  if FInputQueue = '' then
    Exit;
  FProvider.WriteInput(FInputQueue);
  FInputQueue := '';
end;

function TTyTerminalSession.Open(out AError: string): Boolean;
begin
  Result := Open(False, AError);
end;

function TTyTerminalSession.Open(ARequirePty: Boolean;
  out AError: string): Boolean;
var
  Arguments: TProcessArguments;
begin
  if FIsOpen then
  begin
    AError := '';
    Exit(True);
  end;
  if FProfile.Executable = '' then
  begin
    AError := 'The terminal profile names no executable: ' + FProfile.Name;
    Exit(False);
  end;
  SetLength(Arguments, 0);
  if not FProvider.TryStart(FProfile.Executable, Arguments,
    FWorkingDirectory, FCols, FRows, ARequirePty, AError) then
    Exit(False);
  FExitCode := 0;
  FHasExitCode := False;
  FHasOpened := True;
  FIsOpen := True;
  Result := True;
end;

procedure TTyTerminalSession.Close;
begin
  if not FIsOpen then
    Exit;
  FProvider.Stop;
  FInputQueue := '';
  FIsOpen := False;
end;

procedure TTyTerminalSession.Poll;
var
  Watched: Integer;
begin
  if not FIsOpen then
    Exit;
  FlushInputQueue;
  AppendTranscript(FProvider.DrainOutput);
  if FProvider.TryGetExitCode(Watched) then
  begin
    FExitCode := Watched;
    FHasExitCode := True;
  end;
  if not FProvider.IsRunning then
  begin
    if not FHasExitCode and FProvider.TryGetExitCode(Watched) then
    begin
      FExitCode := Watched;
      FHasExitCode := True;
    end;
    FProvider.Stop;
    FInputQueue := '';
    FIsOpen := False;
  end;
end;

procedure TTyTerminalSession.Resize(ACols, ARows: Integer);
begin
  FCols := NormalizedSize(ACols, FCols);
  FRows := NormalizedSize(ARows, FRows);
  if FIsOpen then
    FProvider.Resize(FCols, FRows);
end;

function TTyTerminalSession.TryGetExitCode(
  out AExitCode: Integer): Boolean;
begin
  AExitCode := 0;
  if FHasExitCode then
  begin
    AExitCode := FExitCode;
    Exit(True);
  end;
  if not Assigned(FProvider) then
    Exit(False);
  if not FProvider.TryGetExitCode(AExitCode) then
    Exit(False);
  FExitCode := AExitCode;
  FHasExitCode := True;
  Result := True;
end;

procedure TTyTerminalSession.WriteInput(const AText: UTF8String);
begin
  FInputQueue := FInputQueue + AText;
end;

end.
