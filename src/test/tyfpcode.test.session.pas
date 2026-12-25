unit tyfpcode.test.session;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

type
  TTyTestState = (tesUnknown, tesWaiting, tesRunning, tesPassed, tesFailed,
    tesError, tesIgnored, tesNotRun);

  TTyTestRow = record
    Suite: string;
    Name: string;
    State: TTyTestState;
    Message: string;
    ExceptionClass: string;
    SourceUnit: string;
    Line: Integer;
    Milliseconds: Integer;
  end;

  TTyTestRows = array of TTyTestRow;
  TTyTestNumbers = array of Integer;

  TTyTestPhase = (tepIdle, tepListing, tepRunning);

  TTyTestSession = class
  private
    FChatty: Boolean;
    FDone: Integer;
    FExitCode: Integer;
    FExited: Boolean;
    FListed: Boolean;
    FListing: Integer;
    FOutput: string;
    FPhase: TTyTestPhase;
    FPlan: TTyTestNumbers;
    FProcesses: ITyProcessFactory;
    FReason: string;
    FResultFile: string;
    FRevision: Integer;
    FRows: TTyTestRows;
    FRunner: ITyProcessRunner;
    FSaid: string;
    FStopped: Boolean;
    function PlanText(var ANumbers: TTyTestNumbers): string;
    function Start(const ASpec: TProcessSpec;
      const AArguments: array of string): Boolean;
    procedure EndRun;
    procedure EndList;
    procedure FollowProgress(const AText: string);
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure LeaveOut(AFrom: Integer);
    procedure MarkRunning;
    procedure Release;
    procedure TakeResults(const AResults: TTyTestRows);
  public
    constructor Create(const AProcesses: ITyProcessFactory);
    destructor Destroy; override;
    function List(const ASpec: TProcessSpec): Boolean;
    function Run(const ASpec: TProcessSpec;
      const ANumbers: TTyTestNumbers): Boolean;
    procedure Propose(const ARows: TTyTestRows);
    procedure Poll;
    procedure Stop;
    function CountOf(AState: TTyTestState): Integer;
    function NumbersOf(const AStates: array of TTyTestState):
      TTyTestNumbers;
    function IndexOf(const ASuite, AName: string): Integer;
    property Done: Integer read FDone;
    property IsChatty: Boolean read FChatty;
    property IsListed: Boolean read FListed;
    property Listing: Integer read FListing;
    property Output: string read FOutput;
    property Phase: TTyTestPhase read FPhase;
    property Planned: TTyTestNumbers read FPlan;
    property Reason: string read FReason;
    property Revision: Integer read FRevision;
    property Rows: TTyTestRows read FRows;
  end;

function ReadTestList(const AXml: string; out ARows: TTyTestRows): Boolean;
function ReadTestResults(const AXml: string;
  out ARows: TTyTestRows): Boolean;

resourcestring
  TestsNotListed = 'The program did not list its tests. It ended with %d ' +
    'and wrote: %s';
  TestsNotStarted = 'The test program did not start: %s';
  TestProgramDied = 'The program ended in this test, with exit code %d ' +
    '(%.8x). The tests after it were not run.';
  TestsWithoutResults = 'The program ended with exit code %d and wrote no ' +
    'results.';
  TestWithoutMessage = 'The program ended before it wrote the message of ' +
    'this test. Run the test by itself.';

implementation

uses
  DateUtils, StrUtils, LazUTF8, laz2_DOM, laz2_XMLRead;

const
  LongestArgument = 30000;
  LongestEntity = 12;
  ResultFileFormat = 'tyfpcode-tests-%d-%d.xml';
  LastOutput = 2000;
  EndedStates = [tesPassed, tesFailed, tesError, tesIgnored, tesNotRun];

var
  ResultFiles: Integer = 0;

function NamedAttribute(ANode: TDOMNode; const AName: string): string;
var
  Index: Integer;
begin
  Result := '';
  if Assigned(ANode.Attributes) then
    for Index := 0 to Integer(ANode.Attributes.Length) - 1 do
      if SameText(ANode.Attributes[Index].NodeName, AName) then
        Exit(ANode.Attributes[Index].NodeValue);
end;

function ChildText(ANode: TDOMNode; const AName: string): string;
var
  Child: TDOMNode;
begin
  Child := ANode.FindNode(AName);
  Result := '';
  if Assigned(Child) then
    Result := Trim(Child.TextContent);
end;

function MillisecondsOf(const AElapsed: string): Integer;
var
  Parts: TStringArray;
begin
  Result := 0;
  Parts := AElapsed.Split([':', '.']);
  if Length(Parts) = 4 then
    Result := ((StrToIntDef(Parts[0], 0) * 60 + StrToIntDef(Parts[1], 0)) *
      60 + StrToIntDef(Parts[2], 0)) * 1000 + StrToIntDef(Parts[3], 0);
end;

function StateOf(const AResult: string): TTyTestState;
begin
  case LowerCase(AResult) of
    'ok': Result := tesPassed;
    'failed': Result := tesFailed;
    'error': Result := tesError;
    'ignored': Result := tesIgnored;
  else
    Result := tesUnknown;
  end;
end;

procedure Collect(ANode: TDOMNode; const ASuite: string;
  var ARows: TTyTestRows);
var
  Child: TDOMNode;
  Path: string;
  Row: TTyTestRow;
begin
  Child := ANode.FirstChild;
  while Assigned(Child) do
  begin
    if SameText(Child.NodeName, 'Suite') or
      SameText(Child.NodeName, 'TestSuite') then
    begin
      Path := NamedAttribute(Child, 'Name');
      if (ASuite <> '') and (Path <> '') then
        Path := ASuite + '.' + Path
      else if Path = '' then
        Path := ASuite;
      Collect(Child, Path, ARows);
    end
    else if SameText(Child.NodeName, 'Test') then
    begin
      Row := Default(TTyTestRow);
      Row.Suite := ASuite;
      Row.Name := NamedAttribute(Child, 'Name');
      Row.State := StateOf(NamedAttribute(Child, 'Result'));
      Row.Milliseconds := MillisecondsOf(NamedAttribute(Child,
        'ElapsedTime'));
      Row.Message := ChildText(Child, 'ExceptionMessage');
      if Row.Message = '' then
        Row.Message := ChildText(Child, 'Message');
      Row.ExceptionClass := ChildText(Child, 'ExceptionClass');
      Row.SourceUnit := ChildText(Child, 'SourceUnitName');
      Row.Line := StrToIntDef(ChildText(Child, 'LineNumber'), 0);
      SetLength(ARows, Length(ARows) + 1);
      ARows[High(ARows)] := Row;
    end;
    Child := Child.NextSibling;
  end;
end;

function IsForbiddenInXml(ACode: Integer): Boolean;
begin
  Result := ((ACode < 32) and not (ACode in [9, 10, 13])) or
    ((ACode >= $D800) and (ACode <= $DFFF)) or
    (ACode = $FFFE) or (ACode = $FFFF);
end;

function ReadableXml(const AXml, AEnd: string): string;
var
  Code, Read, Stop, Write: Integer;
  Name: string;
begin
  Result := AXml;
  Stop := RPos(AEnd, Result);
  if Stop > 0 then
    SetLength(Result, Stop + Length(AEnd) - 1);
  if FindInvalidUTF8Codepoint(PChar(Result), Length(Result)) >= 0 then
  begin
    Result := WinCPToUTF8(Result);
    UTF8FixBroken(Result);
  end;
  UniqueString(Result);
  Read := 1;
  Write := 1;
  while Read <= Length(Result) do
  begin
    if IsForbiddenInXml(Ord(Result[Read])) then
      Result[Read] := '?'
    else if (Result[Read] = '&') and (Read + 2 < Length(Result)) and
      (Result[Read + 1] = '#') then
    begin
      Stop := Read + 2;
      while (Stop < Length(Result)) and (Stop < Read + LongestEntity) and
        (Result[Stop] <> ';') do
        Inc(Stop);
      Name := StringReplace(LowerCase(Copy(Result, Read + 2,
        Stop - Read - 2)), 'x', '$', []);
      if (Result[Stop] = ';') and TryStrToInt(Name, Code) and
        IsForbiddenInXml(Code) then
      begin
        Read := Stop;
        Result[Read] := '?';
      end;
    end;
    Result[Write] := Result[Read];
    Inc(Read);
    Inc(Write);
  end;
  SetLength(Result, Write - 1);
end;

function ReadRows(const AXml, ARoot, APart: string;
  out ARows: TTyTestRows): Boolean;
var
  Document: TXMLDocument;
  Start: Integer;
  Stream: TStringStream;
  Top: TDOMNode;
begin
  ARows := nil;
  Result := False;
  Start := Pos('<?xml', AXml);
  if Start = 0 then
    Exit;
  Document := nil;
  Stream := TStringStream.Create(ReadableXml(Copy(AXml, Start, MaxInt),
    '</' + ARoot + '>'));
  try
    try
      ReadXMLFile(Document, Stream);
    except
      on E: Exception do
        Exit;
    end;
    Top := Document.DocumentElement;
    if not Assigned(Top) or not SameText(Top.NodeName, ARoot) then
      Exit;
    if APart <> '' then
      Top := Top.FindNode(APart);
    Result := Assigned(Top);
    if Result then
      Collect(Top, '', ARows);
  finally
    Document.Free;
    Stream.Free;
  end;
end;

function ReadTestList(const AXml: string; out ARows: TTyTestRows): Boolean;
begin
  Result := ReadRows(AXml, 'TestSuites', '', ARows);
end;

function ReadTestResults(const AXml: string;
  out ARows: TTyTestRows): Boolean;
begin
  Result := ReadRows(AXml, 'TestResults', 'TestListing', ARows);
end;

function NextResultFile: string;
begin
  Inc(ResultFiles);
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    Format(ResultFileFormat, [GetProcessID, ResultFiles]);
end;

constructor TTyTestSession.Create(const AProcesses: ITyProcessFactory);
begin
  inherited Create;
  FProcesses := AProcesses;
end;

destructor TTyTestSession.Destroy;
begin
  Release;
  if FResultFile <> '' then
    DeleteFile(FResultFile);
  inherited Destroy;
end;

procedure TTyTestSession.Release;
begin
  if not Assigned(FRunner) then
    Exit;
  FRunner.SetOnChunk(nil);
  FRunner.SetOnExit(nil);
  FRunner := nil;
end;

function TTyTestSession.Start(const ASpec: TProcessSpec;
  const AArguments: array of string): Boolean;
var
  Argument: string;
  Spec: TProcessSpec;
begin
  Release;
  Spec := ASpec;
  Spec.Arguments := Copy(ASpec.Arguments);
  for Argument in AArguments do
  begin
    SetLength(Spec.Arguments, Length(Spec.Arguments) + 1);
    Spec.Arguments[High(Spec.Arguments)] := Argument;
  end;
  Spec.KeepInputOpen := False;
  FOutput := '';
  FSaid := '';
  FReason := '';
  FExited := False;
  FStopped := False;
  FChatty := False;
  Inc(FRevision);
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(Spec);
    Result := True;
  except
    on E: Exception do
    begin
      FRunner := nil;
      FReason := Format(TestsNotStarted, [E.Message]);
      Result := False;
    end;
  end;
end;

function TTyTestSession.List(const ASpec: TProcessSpec): Boolean;
begin
  Result := (FPhase = tepIdle) and Start(ASpec, ['--format=xml', '--list']);
  if Result then
    FPhase := tepListing;
end;

function TTyTestSession.PlanText(var ANumbers: TTyTestNumbers): string;
var
  First, Index, Last, Taken: Integer;
  Suite: string;
  Whole: Boolean;
  Kept: TTyTestNumbers;
  Wanted: array of Boolean;
begin
  Result := '';
  Kept := nil;
  Wanted := nil;
  SetLength(Wanted, Length(FRows));
  for Index in ANumbers do
    Wanted[Index] := True;
  First := 0;
  while First <= High(FRows) do
  begin
    Suite := FRows[First].Suite;
    Last := First;
    while (Last < High(FRows)) and (FRows[Last + 1].Suite = Suite) do
      Inc(Last);
    Taken := 0;
    for Index := First to Last do
      Inc(Taken, Ord(Wanted[Index]));
    Whole := (Taken > Last - First) or
      ((Taken > 0) and (Length(Result) > LongestArgument div 2));
    if Whole and (Suite <> '') then
      Result := Result + ',' + Suite;
    for Index := First to Last do
      if Whole or Wanted[Index] then
      begin
        Kept := Concat(Kept, [Index]);
        if not Whole or (Suite = '') then
          if Suite = '' then
            Result := Result + ',' + FRows[Index].Name
          else
            Result := Result + ',' + Suite + '.' + FRows[Index].Name;
      end;
    First := Last + 1;
  end;
  Delete(Result, 1, 1);
  ANumbers := Kept;
end;

function TTyTestSession.Run(const ASpec: TProcessSpec;
  const ANumbers: TTyTestNumbers): Boolean;
var
  Chosen: string;
  Index: Integer;
begin
  Result := (FPhase = tepIdle) and (Length(ANumbers) > 0);
  if not Result then
    Exit;
  FPlan := Copy(ANumbers);
  Chosen := '--suite=' + PlanText(FPlan);
  if Length(FPlan) = Length(FRows) then
    Chosen := '--all';
  if FResultFile = '' then
    FResultFile := NextResultFile;
  DeleteFile(FResultFile);
  FDone := 0;
  for Index in FPlan do
  begin
    FRows[Index].State := tesWaiting;
    FRows[Index].Message := '';
    FRows[Index].ExceptionClass := '';
    FRows[Index].Line := 0;
    FRows[Index].Milliseconds := 0;
  end;
  Result := Start(ASpec, ['--format=xml', '--progress',
    '--file=' + FResultFile, Chosen]);
  if Result then
  begin
    FPhase := tepRunning;
    MarkRunning;
  end
  else
    LeaveOut(0);
end;

procedure TTyTestSession.Propose(const ARows: TTyTestRows);
begin
  if FListed or (FPhase <> tepIdle) then
    Exit;
  FRows := Copy(ARows);
  Inc(FListing);
  Inc(FRevision);
end;

procedure TTyTestSession.MarkRunning;
begin
  if (FDone <= High(FPlan)) and
    (FRows[FPlan[FDone]].State = tesWaiting) then
    FRows[FPlan[FDone]].State := tesRunning;
end;

procedure TTyTestSession.LeaveOut(AFrom: Integer);
var
  Index: Integer;
begin
  for Index := AFrom to High(FPlan) do
    if not (FRows[FPlan[Index]].State in EndedStates) then
      FRows[FPlan[Index]].State := tesNotRun;
end;

procedure TTyTestSession.FollowProgress(const AText: string);
var
  Before, Index: Integer;
  Mark: Char;
begin
  if FChatty then
    Exit;
  Before := FDone;
  for Mark in AText do
    case Mark of
      '.', 'F', 'E':
        begin
          if FDone > High(FPlan) then
            Break;
          case Mark of
            '.': FRows[FPlan[FDone]].State := tesPassed;
            'F': FRows[FPlan[FDone]].State := tesFailed;
            'E': FRows[FPlan[FDone]].State := tesError;
          end;
          Inc(FDone);
        end;
      #10, #13: Continue;
    else
      FChatty := True;
      Break;
    end;
  if FChatty then
  begin
    for Index := Before to High(FPlan) do
      FRows[FPlan[Index]].State := tesWaiting;
    FDone := Before;
  end
  else
    MarkRunning;
end;

procedure TTyTestSession.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  FOutput := FOutput + AText;
  if not AIsStdErr then
    FSaid := FSaid + AText;
  if (FPhase = tepRunning) and not AIsStdErr then
    FollowProgress(AText);
  if FPhase = tepRunning then
    Inc(FRevision);
end;

procedure TTyTestSession.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExitCode := AExitCode;
  FExited := True;
end;

procedure TTyTestSession.EndList;
var
  Found: TTyTestRows;
  Index, Known: Integer;
begin
  if not ReadTestList(FSaid, Found) then
  begin
    FReason := Format(TestsNotListed, [FExitCode,
      Copy(Trim(FOutput), 1, LastOutput)]);
    Exit;
  end;
  for Index := 0 to High(Found) do
  begin
    Known := Index;
    if (Index > High(FRows)) or (FRows[Index].Name <> Found[Index].Name) or
      (FRows[Index].Suite <> Found[Index].Suite) then
      Known := IndexOf(Found[Index].Suite, Found[Index].Name);
    if Known >= 0 then
      Found[Index] := FRows[Known];
  end;
  FRows := Found;
  FPlan := nil;
  FListed := True;
  Inc(FListing);
end;

procedure TTyTestSession.TakeResults(const AResults: TTyTestRows);
var
  At, Index: Integer;
  Suite: string;
begin
  At := 0;
  for Index := 0 to High(AResults) do
  begin
    while (At <= High(FPlan)) and
      (FRows[FPlan[At]].Name <> AResults[Index].Name) do
      Inc(At);
    if At > High(FPlan) then
      Exit;
    Suite := FRows[FPlan[At]].Suite;
    FRows[FPlan[At]] := AResults[Index];
    FRows[FPlan[At]].Suite := Suite;
    Inc(At);
  end;
end;

function TextOfFile(const APath: string): string;
var
  Stream: TFileStream;
begin
  Result := '';
  if not FileExists(APath) then
    Exit;
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Result, Stream.Size);
      if Result <> '' then
        Stream.ReadBuffer(Result[1], Length(Result));
    finally
      Stream.Free;
    end;
  except
    on E: EStreamError do
      Result := '';
  end;
end;

procedure TTyTestSession.EndRun;
var
  Index: Integer;
  Results: TTyTestRows;
begin
  if ReadTestResults(TextOfFile(FResultFile), Results) then
  begin
    TakeResults(Results);
    FDone := Length(FPlan);
    LeaveOut(0);
    Exit;
  end;
  for Index := 0 to FDone - 1 do
    if FRows[FPlan[Index]].State in [tesFailed, tesError] then
      FRows[FPlan[Index]].Message := TestWithoutMessage;
  if FStopped then
  begin
    LeaveOut(FDone);
    Exit;
  end;
  if not FChatty and (FDone <= High(FPlan)) then
  begin
    FRows[FPlan[FDone]].State := tesError;
    FRows[FPlan[FDone]].Message := Format(TestProgramDied, [FExitCode,
      Cardinal(FExitCode)]);
  end;
  FReason := Format(TestsWithoutResults, [FExitCode]);
  LeaveOut(0);
end;

procedure TTyTestSession.Poll;
var
  Ended: TTyTestPhase;
begin
  if not Assigned(FRunner) then
    Exit;
  FRunner.Poll;
  if not FExited then
    Exit;
  FRunner := nil;
  Ended := FPhase;
  FPhase := tepIdle;
  if Ended = tepListing then
    EndList
  else if Ended = tepRunning then
    EndRun;
  Inc(FRevision);
end;

procedure TTyTestSession.Stop;
begin
  FStopped := True;
  if Assigned(FRunner) then
    FRunner.RequestStop;
end;

function TTyTestSession.CountOf(AState: TTyTestState): Integer;
var
  Row: TTyTestRow;
begin
  Result := 0;
  for Row in FRows do
    Inc(Result, Ord(Row.State = AState));
end;

function TTyTestSession.NumbersOf(
  const AStates: array of TTyTestState): TTyTestNumbers;
var
  Index: Integer;
  State: TTyTestState;
begin
  Result := nil;
  for Index := 0 to High(FRows) do
    for State in AStates do
      if FRows[Index].State = State then
        Result := Concat(Result, [Index]);
end;

function TTyTestSession.IndexOf(const ASuite, AName: string): Integer;
begin
  for Result := 0 to High(FRows) do
    if (FRows[Result].Name = AName) and (FRows[Result].Suite = ASuite) then
      Exit;
  Result := -1;
end;

end.
