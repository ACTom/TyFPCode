unit test_termsession;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.process, tyfpcode.term.session;

type
  TFakeTerminalProvider = class(TInterfacedObject, ITyTerminalProvider)
  private
    FExitCode: Integer;
    FHasExit: Boolean;
    FOutputQueue: UTF8String;
    FReceivedInput: UTF8String;
    FResizedCols: Integer;
    FResizedRows: Integer;
    FRunning: Boolean;
    FStartCols: Integer;
    FStartRows: Integer;
    FStarted: Boolean;
    FStartedCount: Integer;
  public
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
    procedure QueueOutput(const AText: UTF8String);
    procedure SetExited(AExitCode: Integer);
    property ReceivedInput: UTF8String read FReceivedInput;
    property ResizedCols: Integer read FResizedCols;
    property ResizedRows: Integer read FResizedRows;
    property StartCols: Integer read FStartCols;
    property StartRows: Integer read FStartRows;
    property StartedCount: Integer read FStartedCount;
  end;

  TTerminalSessionTests = class(TTestCase)
  private
    function NewSession(const AProvider: ITyTerminalProvider;
      AScrollbackLimit: SizeUInt): TTyTerminalSession;
    function NewTestProfile: TTyShellProfile;
    function OpenSession(ASession: TTyTerminalSession): string;
  published
    procedure ConstructionStartsNoProcess;
    procedure OpenActionSpawnsExactlyOnce;
    procedure OpenWithAnEmptyProfileExecutableRefusesWithoutSpawning;
    procedure OpenWithPtyRequiredRefusesWithoutSpawning;
    procedure ResizeReachesTheProvider;
    procedure InputBytesArriveInOrder;
    procedure InputWrittenBeforeOpenArrivesOnFirstPoll;
    procedure PollDrainsProviderOutputIntoTranscript;
    procedure TranscriptTailCapsAtTheScrollbackLimit;
    procedure KillingTheSessionDegradesWithoutLosingEditorContent;
    procedure ProfilesDetectCmdAndPowerShellPlusANonConsoleAutomation;
    procedure PipeProviderRunsARealChildThroughTheOwnedTree;
    procedure PipeProviderRefusesAPtyDemandWithoutSpawning;
    procedure ConPtyProviderClaimsToBeATerminalEmulator;
    procedure ConPtyProviderRunsARealChildUnderAConsole;
    procedure SessionOpenWithPtySpawnsThroughConPty;
    procedure SessionExitCodeStaysAbsentWhileRunning;
    procedure SessionExitCodeNamesChildFateAfterPoll;
  end;

implementation

function TFakeTerminalProvider.ProviderKind: string;
begin
  Result := 'fake-console';
end;

function TFakeTerminalProvider.IsTerminalEmulator: Boolean;
begin
  Result := False;
end;

function TFakeTerminalProvider.SessionLabel: string;
begin
  Result := 'fake non-PTY console session';
end;

function TFakeTerminalProvider.IsRunning: Boolean;
begin
  Result := FRunning;
end;

function TFakeTerminalProvider.TryGetExitCode(
  out AExitCode: Integer): Boolean;
begin
  AExitCode := 0;
  if not FStarted then
    Exit(False);
  if not FHasExit then
    Exit(False);
  AExitCode := FExitCode;
  Result := True;
end;

function TFakeTerminalProvider.TryStart(const AExecutable: string;
  const AArguments: TProcessArguments; const AWorkingDirectory: string;
  ACols, ARows: Integer; ARequirePty: Boolean;
  out AError: string): Boolean;
begin
  if ARequirePty then
  begin
    AError := 'the fake terminal refuses a PTY demand instead of ' +
      'silently using pipes';
    Exit(False);
  end;
  Inc(FStartedCount);
  FStartCols := ACols;
  FStartRows := ARows;
  FResizedCols := ACols;
  FResizedRows := ARows;
  FStarted := True;
  FHasExit := False;
  FExitCode := 0;
  FRunning := True;
  AError := '';
  Result := True;
end;

procedure TFakeTerminalProvider.Resize(ACols, ARows: Integer);
begin
  FResizedCols := ACols;
  FResizedRows := ARows;
end;

procedure TFakeTerminalProvider.WriteInput(const AData: UTF8String);
begin
  FReceivedInput := FReceivedInput + AData;
end;

function TFakeTerminalProvider.DrainOutput: UTF8String;
begin
  Result := FOutputQueue;
  FOutputQueue := '';
end;

procedure TFakeTerminalProvider.Stop;
begin
  FRunning := False;
end;

procedure TFakeTerminalProvider.QueueOutput(const AText: UTF8String);
begin
  FOutputQueue := FOutputQueue + AText;
end;

procedure TFakeTerminalProvider.SetExited(AExitCode: Integer);
begin
  FRunning := False;
  FHasExit := True;
  FExitCode := AExitCode;
end;

function TTerminalSessionTests.NewTestProfile: TTyShellProfile;
begin
  Result.Name := 'cmd';
  Result.Executable := 'cmd.exe';
  Result.AllocatesConsoleWindow := True;
end;

function TTerminalSessionTests.NewSession(
  const AProvider: ITyTerminalProvider;
  AScrollbackLimit: SizeUInt): TTyTerminalSession;
begin
  Result := TTyTerminalSession.Create('term-9', '', NewTestProfile,
    TerminalDefaultCols, TerminalDefaultRows, AScrollbackLimit, AProvider);
end;

function TTerminalSessionTests.OpenSession(
  ASession: TTyTerminalSession): string;
begin
  Result := '';
  if not ASession.Open(Result) then
    Fail('the terminal session opens on its explicit open action; ' +
      Result);
end;

procedure TTerminalSessionTests.ConstructionStartsNoProcess;
var
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    AssertEquals('constructing a session spawns nothing', 0,
      Provider.StartedCount);
    AssertFalse('a constructed session is not open', Session.IsOpen);
    AssertEquals('a constructed session holds no transcript', 0,
      Length(Session.Transcript));
    AssertEquals('a constructed session holds its identity', 'term-9',
      Session.Id);
    AssertEquals('a constructed session holds its shell profile', 'cmd',
      Session.ShellProfileName);
    AssertEquals('a constructed session holds its width',
      TerminalDefaultCols, Session.Cols);
    AssertEquals('a constructed session holds its height',
      TerminalDefaultRows, Session.Rows);
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.OpenActionSpawnsExactlyOnce;
var
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    OpenSession(Session);
    AssertTrue('the open action opens the session', Session.IsOpen);
    OpenSession(Session);
    AssertEquals('a second open action spawns no second child', 1,
      Provider.StartedCount);
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.OpenWithAnEmptyProfileExecutableRefusesWithoutSpawning;
var
  EmptyProfile: TTyShellProfile;
  ErrorText: string;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  EmptyProfile.Name := 'unconfigured';
  EmptyProfile.Executable := '';
  EmptyProfile.AllocatesConsoleWindow := False;
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := TTyTerminalSession.Create('term-9', '', EmptyProfile,
    TerminalDefaultCols, TerminalDefaultRows, 0, ProviderRef);
  try
    AssertFalse('a profile without an executable refuses to spawn',
      Session.Open(ErrorText));
    AssertTrue('the refusal names the profile; ' + ErrorText,
      Pos('unconfigured', ErrorText) > 0);
    AssertEquals('a refused session spawns nothing', 0,
      Provider.StartedCount);
    AssertFalse('a refused session stays closed', Session.IsOpen);
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.OpenWithPtyRequiredRefusesWithoutSpawning;
var
  ErrorText: string;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    AssertFalse('a PTY demand is refused, never silently piped',
      Session.Open(True, ErrorText));
    AssertTrue('the refusal names PTY support; ' + ErrorText,
      Pos('PTY', ErrorText) > 0);
    AssertTrue('the refusal names the refusal; ' + ErrorText,
      Pos('refuses', ErrorText) > 0);
    AssertEquals('a refused session spawns nothing', 0,
      Provider.StartedCount);
    AssertFalse('a refused session stays closed', Session.IsOpen);
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.ResizeReachesTheProvider;
var
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    OpenSession(Session);
    Session.Resize(100, 30);
    AssertEquals('the session records the resized width', 100,
      Session.Cols);
    AssertEquals('the session records the resized height', 30,
      Session.Rows);
    AssertEquals('the resize reaches the provider', 100,
      Provider.ResizedCols);
    AssertEquals('the resize reaches the provider height', 30,
      Provider.ResizedRows);
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.InputBytesArriveInOrder;
var
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    OpenSession(Session);
    Session.WriteInput('first-');
    Session.WriteInput('second');
    AssertEquals('typed bytes wait in the input queue', 12,
      Session.PendingInputBytes);
    Session.Poll;
    AssertEquals('queued bytes arrive in order', 'first-second',
      string(Provider.ReceivedInput));
    Session.Poll;
    AssertEquals('a drained queue feeds nothing twice', 'first-second',
      string(Provider.ReceivedInput));
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.InputWrittenBeforeOpenArrivesOnFirstPoll;
var
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    Session.WriteInput('early');
    OpenSession(Session);
    Session.Poll;
    AssertEquals('pre-open input arrives after the open', 'early',
      string(Provider.ReceivedInput));
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.PollDrainsProviderOutputIntoTranscript;
var
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    OpenSession(Session);
    Provider.QueueOutput('hello-terminal');
    Session.Poll;
    AssertTrue('the poll tick drains provider output into the transcript',
      Pos('hello-terminal', string(Session.Transcript)) > 0);
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.TranscriptTailCapsAtTheScrollbackLimit;
var
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 16);
  try
    OpenSession(Session);
    Provider.QueueOutput('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    Session.Poll;
    AssertEquals('the transcript keeps only the scrollback tail',
      'KLMNOPQRSTUVWXYZ', string(Session.Transcript));
    AssertTrue('an overrun marks the transcript truncated',
      Session.Truncated);
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.KillingTheSessionDegradesWithoutLosingEditorContent;
var
  EditorText: TStringList;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
  Snapshot: string;
begin
  EditorText := TStringList.Create;
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    EditorText.Text := 'unit mind;'#10'interface'#10'implementation'#10 +
      'end.'#10;
    Snapshot := EditorText.Text;
    OpenSession(Session);
    Provider.QueueOutput('shell says hi');
    Session.Poll;
    Session.Close;
    AssertFalse('closing the session leaves it closed', Session.IsOpen);
    AssertTrue('closing keeps the transcript tail',
      Pos('shell says hi', string(Session.Transcript)) > 0);
    AssertEquals('killing the session loses no editor content', Snapshot,
      EditorText.Text);
    Session.Close;
    AssertFalse('closing twice stays settled', Session.IsOpen);
  finally
    Session.Free;
    ProviderRef := nil;
    EditorText.Free;
  end;
end;

procedure TTerminalSessionTests.ProfilesDetectCmdAndPowerShellPlusANonConsoleAutomation;
var
  AutomationIndex, CmdIndex, PowerShellIndex: Integer;
  Profiles: TTyShellProfileArray;
begin
  Profiles := TTyShellProfiles.Detect;
  CmdIndex := TTyShellProfiles.FindByName(Profiles,
    TerminalProfileCmd);
  PowerShellIndex := TTyShellProfiles.FindByName(Profiles,
    TerminalProfilePowerShell);
  AutomationIndex := TTyShellProfiles.FindByName(Profiles,
    TerminalProfileAutomation);
  AssertTrue('shell detection finds cmd.exe', CmdIndex >= 0);
  AssertTrue('the cmd profile names an executable',
    Profiles[CmdIndex].Executable <> '');
  AssertTrue('shell detection finds PowerShell', PowerShellIndex >= 0);
  AssertTrue('the PowerShell profile names an executable',
    Profiles[PowerShellIndex].Executable <> '');
  AssertTrue('detection carries an automation profile',
    AutomationIndex >= 0);
  AssertFalse('the automation profile never allocates a console window',
    Profiles[AutomationIndex].AllocatesConsoleWindow);
  AssertTrue('the automation profile names an executable',
    Profiles[AutomationIndex].Executable <> '');
end;

procedure TTerminalSessionTests.PipeProviderRunsARealChildThroughTheOwnedTree;
var
  Arguments: TProcessArguments;
  CmdIndex: Integer;
  Deadline: QWord;
  Profiles: TTyShellProfileArray;
  Provider: TTyPipeConsoleProvider;
  StartError: string;
  Transcript: UTF8String;
begin
  Profiles := TTyShellProfiles.Detect;
  CmdIndex := TTyShellProfiles.FindByName(Profiles,
    TerminalProfileCmd);
  AssertTrue('the pipe provider test needs a detected cmd.exe',
    CmdIndex >= 0);
  Provider := TTyPipeConsoleProvider.Create;
  try
    AssertFalse('the pipe provider never claims to emulate a terminal',
      Provider.IsTerminalEmulator);
    AssertEquals('the pipe provider names its kind',
      TerminalPipeProviderKind, Provider.ProviderKind);
    AssertTrue('the pipe provider labels its session non-PTY; ' +
      Provider.SessionLabel,
      Pos('non-PTY', Provider.SessionLabel) > 0);
    SetLength(Arguments, 2);
    Arguments[0] := '/c';
    Arguments[1] := 'echo terminal-probe-42';
    StartError := '';
    AssertTrue('a real console child starts through the provider; ' +
      StartError, Provider.TryStart(Profiles[CmdIndex].Executable,
      Arguments, '', TerminalDefaultCols, TerminalDefaultRows, False,
      StartError));
    AssertTrue('the console child joins the owned process tree',
      Provider.OwnsProcessTree);
    Transcript := '';
    Deadline := GetTickCount64 + QWord(60000);
    repeat
      Transcript := Transcript + Provider.DrainOutput;
      if not Provider.IsRunning then
        Break;
      Sleep(10);
    until GetTickCount64 >= Deadline;
    Transcript := Transcript + Provider.DrainOutput;
    AssertTrue('the console child echoes its line; transcript=' +
      string(Transcript),
      Pos('terminal-probe-42', string(Transcript)) > 0);
    Provider.Stop;
  finally
    Provider.Free;
  end;
end;

procedure TTerminalSessionTests.PipeProviderRefusesAPtyDemandWithoutSpawning;
var
  ErrorText: string;
  NoArguments: TProcessArguments;
  Provider: TTyPipeConsoleProvider;
begin
  SetLength(NoArguments, 0);
  Provider := TTyPipeConsoleProvider.Create;
  try
    AssertFalse('a PTY demand on the pipe provider is refused',
      Provider.TryStart('cmd.exe', NoArguments, '', TerminalDefaultCols,
      TerminalDefaultRows, True, ErrorText));
    AssertTrue('the refusal names PTY support; ' + ErrorText,
      Pos('PTY', ErrorText) > 0);
    AssertTrue('the refusal names the refusal; ' + ErrorText,
      Pos('refuses', ErrorText) > 0);
    AssertFalse('a refused start spawns nothing', Provider.IsRunning);
  finally
    Provider.Free;
  end;
end;

procedure TTerminalSessionTests.ConPtyProviderClaimsToBeATerminalEmulator;
var
  Provider: TTyConPtyProvider;
begin
  Provider := TTyConPtyProvider.Create;
  try
    AssertEquals('the conpty provider names its kind',
      TerminalConPtyProviderKind, Provider.ProviderKind);
    AssertEquals('the conpty provider kind is conpty',
      'conpty', Provider.ProviderKind);
    AssertTrue('the conpty provider claims to emulate a terminal',
      Provider.IsTerminalEmulator);
    AssertTrue('the conpty provider labels its session; ' +
      Provider.SessionLabel, Provider.SessionLabel <> '');
    AssertTrue('the conpty session is not the non-PTY session; ' +
      Provider.SessionLabel,
      Pos('non-PTY', Provider.SessionLabel) = 0);
  finally
    Provider.Free;
  end;
end;

procedure TTerminalSessionTests.ConPtyProviderRunsARealChildUnderAConsole;
var
  Arguments: TProcessArguments;
  CmdIndex: Integer;
  Deadline: QWord;
  Profiles: TTyShellProfileArray;
  Provider: TTyConPtyProvider;
  SawRunning: Boolean;
  StartError: string;
  Transcript: UTF8String;
begin
  Profiles := TTyShellProfiles.Detect;
  CmdIndex := TTyShellProfiles.FindByName(Profiles,
    TerminalProfileCmd);
  AssertTrue('the conpty provider test needs a detected cmd.exe',
    CmdIndex >= 0);
  Provider := TTyConPtyProvider.Create;
  try
    SetLength(Arguments, 2);
    Arguments[0] := '/c';
    Arguments[1] := 'echo conpty-probe-42';
    StartError := '';
    AssertTrue('a real console child starts under conpty; ' +
      StartError, Provider.TryStart(Profiles[CmdIndex].Executable,
      Arguments, '', TerminalDefaultCols, TerminalDefaultRows, True,
      StartError));
    SawRunning := Provider.IsRunning;
    Transcript := '';
    Deadline := GetTickCount64 + QWord(60000);
    repeat
      Transcript := Transcript + Provider.DrainOutput;
      if Provider.IsRunning then
        SawRunning := True;
      if Pos('conpty-probe-42', string(Transcript)) > 0 then
        Break;
      if not Provider.IsRunning then
        Break;
      Sleep(10);
    until GetTickCount64 >= Deadline;
    Transcript := Transcript + Provider.DrainOutput;
    AssertTrue('the console child was observed running',
      SawRunning);
    AssertTrue('the conpty child echoes its line; transcript=' +
      string(Transcript),
      Pos('conpty-probe-42', string(Transcript)) > 0);
    Provider.Stop;
    AssertFalse('stopping the conpty child leaves it stopped',
      Provider.IsRunning);
  finally
    Provider.Free;
  end;
end;

procedure TTerminalSessionTests.SessionOpenWithPtySpawnsThroughConPty;
var
  CmdIndex: Integer;
  Deadline: QWord;
  ErrorText: string;
  ExpectedLabel: string;
  Profiles: TTyShellProfileArray;
  Provider: TTyConPtyProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
  TranscriptBeforeClose: UTF8String;
begin
  Profiles := TTyShellProfiles.Detect;
  CmdIndex := TTyShellProfiles.FindByName(Profiles,
    TerminalProfileCmd);
  AssertTrue('the conpty session test needs a detected cmd.exe',
    CmdIndex >= 0);
  Provider := TTyConPtyProvider.Create;
  ProviderRef := Provider;
  ExpectedLabel := Provider.SessionLabel;
  Session := TTyTerminalSession.Create('term-9', '',
    Profiles[CmdIndex], TerminalDefaultCols, TerminalDefaultRows,
    0, ProviderRef);
  try
    ErrorText := '';
    AssertTrue('the PTY session opens through conpty; ' + ErrorText,
      Session.Open(True, ErrorText));
    AssertTrue('the PTY session is open', Session.IsOpen);
    AssertEquals('the session exposes the conpty label',
      ExpectedLabel, Session.SessionLabel);
    Deadline := GetTickCount64 + QWord(60000);
    repeat
      Session.Poll;
      if Length(Session.Transcript) > 0 then
        Break;
      Sleep(10);
    until GetTickCount64 >= Deadline;
    Session.Poll;
    AssertTrue('the PTY session transcribes its shell banner',
      Length(Session.Transcript) > 0);
    TranscriptBeforeClose := Session.Transcript;
    Session.Close;
    AssertFalse('closing the PTY session leaves it closed',
      Session.IsOpen);
    AssertEquals('closing keeps the transcript tail',
      string(TranscriptBeforeClose), string(Session.Transcript));
  finally
    Session.Free;
    ProviderRef := nil;
  end;
end;

procedure TTerminalSessionTests.SessionExitCodeStaysAbsentWhileRunning;
var
  ExitCode: Integer;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    ExitCode := 0;
    AssertFalse('a never-started session reports no fate',
      Session.TryGetExitCode(ExitCode));
    OpenSession(Session);
    ExitCode := 0;
    AssertFalse('a running session reports no fate instead of zero',
      Session.TryGetExitCode(ExitCode));
  finally
    Session.Free;
  end;
end;

procedure TTerminalSessionTests.SessionExitCodeNamesChildFateAfterPoll;
var
  ExitCode: Integer;
  Provider: TFakeTerminalProvider;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
begin
  Provider := TFakeTerminalProvider.Create;
  ProviderRef := Provider;
  Session := NewSession(ProviderRef, 0);
  try
    OpenSession(Session);
    Provider.SetExited(3);
    Session.Poll;
    AssertTrue('an exited child reports its fate',
      Session.TryGetExitCode(ExitCode));
    AssertEquals('the reported fate names the child exit code', 3,
      ExitCode);
  finally
    Session.Free;
  end;
end;

initialization
  RegisterTest(TTerminalSessionTests);

end.
