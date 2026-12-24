unit tyfpcode.vcs.gitrunner;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

type
  TTyGitAnswer = record
    Id: Integer;
    Command: string;
    Succeeded: Boolean;
    Cancelled: Boolean;
    ExitCode: Integer;
    Output: RawByteString;
    Error: string;
  end;

  TTyGitAnswerEvent = procedure(const AAnswer: TTyGitAnswer) of object;
  TTyGitTextEvent = procedure(const AText: string) of object;

  TTyGitQuestion = record
    Id: Integer;
    Root: string;
    Arguments: TStringArray;
  end;

  TTyGitRunner = class
  private
    FAsked: array of TTyGitQuestion;
    FCancelled: Boolean;
    FError: RawByteString;
    FExitCode: Integer;
    FExited: Boolean;
    FGitExecutable: string;
    FNextId: Integer;
    FOnAnswer: TTyGitAnswerEvent;
    FOnText: TTyGitTextEvent;
    FOutput: RawByteString;
    FProcesses: ITyProcessFactory;
    FRunner: ITyProcessRunner;
    FRunning: TTyGitQuestion;
    procedure Answer(ASucceeded: Boolean);
    procedure Begin_;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure Tell(const AText: string);
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AGitExecutable: string);
    destructor Destroy; override;
    function Ask(const ARoot: string;
      const AArguments: array of string): Integer;
    procedure Cancel;
    procedure Forget(AId: Integer);
    procedure Poll;
    function Busy: Boolean;
    function IsStopping: Boolean;
    function IsWaiting(AId: Integer): Boolean;
    property GitExecutable: string read FGitExecutable;
    property OnAnswer: TTyGitAnswerEvent read FOnAnswer write FOnAnswer;
    property OnText: TTyGitTextEvent read FOnText write FOnText;
  end;

resourcestring
  GitCancelledText = 'The command was cancelled.';
  GitFailedFormat = 'Git ended with exit code %d.';

function GitSentence(const AError: string): string;
function WithoutSecrets(const AText: string): string;

implementation

uses
  StrUtils, tyfpcode.vcs.registry;

function WithoutSecrets(const AText: string): string;
var
  At, Finish, Start: Integer;
begin
  Result := AText;
  Start := PosEx('://', Result, 1);
  while Start > 0 do
  begin
    Inc(Start, 3);
    Finish := Start;
    At := 0;
    while (Finish <= Length(Result)) and
      not (Result[Finish] in ['/', ' ', #9, #10, #13, '''', '"']) do
    begin
      if Result[Finish] = '@' then
        At := Finish;
      Inc(Finish);
    end;
    if (At > 0) and (Pos(':', Copy(Result, Start, At - Start)) > 0) then
      Result := Copy(Result, 1, Start - 1) + '***' +
        Copy(Result, At, MaxInt);
    Start := PosEx('://', Result, Start);
  end;
end;

function GitSentence(const AError: string): string;
var
  First, Line, Plain: string;
begin
  First := '';
  Result := '';
  for Line in AError.Split([#10]) do
  begin
    Plain := Trim(Line);
    if Plain = '' then
      Continue;
    if (Copy(Plain, 1, 7) = 'fatal: ') and (Result = '') then
      Result := Copy(Plain, 8, MaxInt)
    else if (Copy(Plain, 1, 7) = 'error: ') and (First = '') then
      First := Copy(Plain, 8, MaxInt)
    else if (First = '') and (Copy(Plain, 1, 5) <> 'hint:') and
      (Copy(Plain, 1, 8) <> 'remote: ') and
      (Copy(Plain, 1, 5) <> 'From ') and (Copy(Plain, 1, 3) <> 'To ') then
      First := Plain;
  end;
  if (First <> '') and ((Result = '') or
    (Pos('unable to access', Result) = 0) and (Pos('error: ', AError) > 0)) then
    Result := First;
end;

constructor TTyGitRunner.Create(const AProcesses: ITyProcessFactory;
  const AGitExecutable: string);
begin
  inherited Create;
  FProcesses := AProcesses;
  FGitExecutable := AGitExecutable;
end;

destructor TTyGitRunner.Destroy;
begin
  FOnAnswer := nil;
  FOnText := nil;
  if Assigned(FRunner) then
  begin
    FRunner.SetOnChunk(nil);
    FRunner.SetOnExit(nil);
    if FRunner.IsRunning then
      FRunner.RequestStop;
  end;
  FRunner := nil;
  inherited Destroy;
end;

function TTyGitRunner.Ask(const ARoot: string;
  const AArguments: array of string): Integer;
var
  Index: Integer;
  Question: TTyGitQuestion;
begin
  Inc(FNextId);
  Result := FNextId;
  Question.Id := Result;
  Question.Root := ARoot;
  Question.Arguments := nil;
  SetLength(Question.Arguments, Length(AArguments));
  for Index := 0 to High(AArguments) do
    Question.Arguments[Index] := AArguments[Index];
  SetLength(FAsked, Length(FAsked) + 1);
  FAsked[High(FAsked)] := Question;
end;

procedure TTyGitRunner.Forget(AId: Integer);
var
  Index, Kept: Integer;
begin
  Kept := 0;
  for Index := 0 to High(FAsked) do
    if FAsked[Index].Id <> AId then
    begin
      FAsked[Kept] := FAsked[Index];
      Inc(Kept);
    end;
  SetLength(FAsked, Kept);
  if (AId = 0) or not Assigned(FRunner) or (FRunning.Id <> AId) then
    Exit;
  FRunning.Id := 0;
  if FCancelled then
    Exit;
  FCancelled := True;
  FRunner.RequestStop;
end;

function TTyGitRunner.IsStopping: Boolean;
begin
  Result := Assigned(FRunner) and FCancelled;
end;

procedure TTyGitRunner.Cancel;
begin
  FAsked := nil;
  if not Assigned(FRunner) or FCancelled then
    Exit;
  FCancelled := True;
  FRunner.RequestStop;
end;

function TTyGitRunner.Busy: Boolean;
begin
  Result := Assigned(FRunner) or (Length(FAsked) > 0);
end;

function TTyGitRunner.IsWaiting(AId: Integer): Boolean;
var
  Question: TTyGitQuestion;
begin
  Result := (AId > 0) and Assigned(FRunner) and (FRunning.Id = AId);
  for Question in FAsked do
    Result := Result or (Question.Id = AId);
end;

procedure TTyGitRunner.Tell(const AText: string);
begin
  if Assigned(FOnText) and (AText <> '') then
    FOnText(WithoutSecrets(AText));
end;

procedure TTyGitRunner.HandleChunk(Sender: TObject; const AText: UTF8String;
  AIsStdErr: Boolean);
begin
  if AIsStdErr then
    FError := FError + RawByteString(AText)
  else
    FOutput := FOutput + RawByteString(AText);
end;

procedure TTyGitRunner.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
  FExitCode := AExitCode;
end;

procedure TTyGitRunner.Begin_;
var
  Index: Integer;
  Spec: TProcessSpec;
begin
  FRunning := FAsked[0];
  for Index := 0 to High(FAsked) - 1 do
    FAsked[Index] := FAsked[Index + 1];
  SetLength(FAsked, Length(FAsked) - 1);
  FCancelled := False;
  FExited := False;
  FExitCode := 0;
  FError := '';
  FOutput := '';
  Spec := Default(TProcessSpec);
  Spec.Executable := FGitExecutable;
  Spec.Arguments := GitSpawnArguments(FRunning.Arguments);
  Spec.WorkingDirectory := FRunning.Root;
  Spec.MaxBufferedBytes := ProcessPassesOutput;
  SetLength(Spec.Environment, 2);
  Spec.Environment[0].Name := 'GIT_TERMINAL_PROMPT';
  Spec.Environment[0].Value := '0';
  Spec.Environment[1].Name := 'GIT_MERGE_AUTOEDIT';
  Spec.Environment[1].Value := 'no';
  Tell('> git ' + string.Join(' ', FRunning.Arguments));
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    if FGitExecutable = '' then
      raise EArgumentException.Create(GitMissingText);
    FRunner.Start(Spec);
  except
    on E: Exception do
    begin
      FError := E.Message;
      Answer(False);
    end;
  end;
end;

procedure TTyGitRunner.Answer(ASucceeded: Boolean);
var
  Done: TTyGitAnswer;
begin
  Done.Id := FRunning.Id;
  Done.Command := 'git ' + string.Join(' ', FRunning.Arguments);
  Done.Succeeded := ASucceeded and not FCancelled;
  Done.Cancelled := FCancelled;
  Done.ExitCode := FExitCode;
  Done.Output := FOutput;
  Done.Error := WithoutSecrets(Trim(string(FError)));
  if FCancelled then
    Done.Error := GitCancelledText
  else if not ASucceeded and (Done.Error = '') then
  begin
    Done.Error := WithoutSecrets(Trim(string(FOutput)));
    if Done.Error = '' then
      Done.Error := Format(GitFailedFormat, [FExitCode]);
  end;
  FRunner.SetOnChunk(nil);
  FRunner.SetOnExit(nil);
  FRunner := nil;
  FOutput := '';
  FError := '';
  Tell(Done.Error);
  if (Done.Id > 0) and Assigned(FOnAnswer) then
    FOnAnswer(Done);
end;

procedure TTyGitRunner.Poll;
begin
  if Assigned(FRunner) then
  begin
    FRunner.Poll;
    if FExited then
      Answer(FExitCode = 0)
    else if FCancelled and
      (FRunner.StopOutcome = psoDeadlineExceeded) then
      Answer(False);
  end;
  if not Assigned(FRunner) and (Length(FAsked) > 0) then
    Begin_;
end;

end.
