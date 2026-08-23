unit test_process;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.process;

type
  TProcessSessionTests = class(TTestCase)
  private
    FTempDir: string;
    function CaptureStartFailure(const ASpec: TProcessSpec): string;
    function EmptySpec: TProcessSpec;
  protected
    procedure SetUp; override;
  published
    procedure IdleSessionIgnoresPollAndStopRequests;
    procedure StartRejectsASpecWithoutAnExecutable;
    procedure StartReportsAnExecutableThatCannotBeLaunched;
    procedure CommandTextQuotesOnlyEntriesContainingSpaces;
  end;

implementation

procedure TProcessSessionTests.SetUp;
begin
  inherited SetUp;
  FTempDir := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ty fpcode process' + PathDelim;
end;

function TProcessSessionTests.EmptySpec: TProcessSpec;
begin
  Result.Executable := '';
  SetLength(Result.Arguments, 0);
  Result.WorkingDirectory := '';
  Result.MaxBufferedBytes := 0;
end;

function TProcessSessionTests.CaptureStartFailure(
  const ASpec: TProcessSpec): string;
var
  Session: TProcessSession;
begin
  Result := '';
  Session := TProcessSession.Create;
  try
    try
      Session.Start(ASpec);
    except
      on E: Exception do
        Result := E.ClassName + '|' + E.Message;
    end;
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.IdleSessionIgnoresPollAndStopRequests;
var
  Session: TProcessSession;
begin
  Session := TProcessSession.Create;
  try
    AssertFalse('a session without a process is not running', Session.Running);
    Session.Poll;
    Session.RequestStop;
    Session.Poll;
    AssertFalse('polling an idle session starts nothing', Session.Running);
    AssertEquals('an idle session has no exit code', 0, Session.ExitCode);
    AssertEquals('an idle session records no stop outcome',
      Ord(psoNone), Ord(Session.StopOutcome));
    AssertEquals('an idle session retained no output', '',
      string(Session.StdOutText));
    AssertEquals('an idle session retained no error output', '',
      string(Session.StdErrText));
  finally
    Session.Free;
  end;
end;

procedure TProcessSessionTests.StartRejectsASpecWithoutAnExecutable;
var
  Spec: TProcessSpec;
begin
  Spec := EmptySpec;
  AssertEquals('starting without an executable is rejected',
    'ETyProcessError|Cannot start a process without an executable',
    CaptureStartFailure(Spec));
end;

procedure TProcessSessionTests.StartReportsAnExecutableThatCannotBeLaunched;
var
  Failure, MissingExecutable: string;
  Spec: TProcessSpec;
begin
  MissingExecutable := FTempDir + 'no such tool.exe';
  Spec := EmptySpec;
  Spec.Executable := MissingExecutable;
  Failure := CaptureStartFailure(Spec);
  AssertTrue('the failure is typed: ' + Failure,
    Pos('ETyProcessError|', Failure) = 1);
  AssertTrue('the failure explains that the process did not start: ' + Failure,
    Pos('Could not start process ', Failure) > 0);
  AssertTrue('the failure names the executable: ' + Failure,
    Pos(MissingExecutable, Failure) > 0);
end;

procedure TProcessSessionTests.CommandTextQuotesOnlyEntriesContainingSpaces;
var
  Spec: TProcessSpec;
begin
  Spec := EmptySpec;
  Spec.Executable := 'C:\ty tools\fpc.exe';
  SetLength(Spec.Arguments, 3);
  Spec.Arguments[0] := '-B';
  Spec.Arguments[1] := '-FEC:\ty out\artifacts';
  Spec.Arguments[2] := 'C:\src\main.lpr';
  AssertEquals('presentation quotes spaced entries only',
    '"C:\ty tools\fpc.exe" -B "-FEC:\ty out\artifacts" C:\src\main.lpr',
    FormatProcessCommand(Spec));
end;

initialization
  RegisterTest(TProcessSessionTests);

end.
