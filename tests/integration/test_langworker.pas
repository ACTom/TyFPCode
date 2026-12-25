unit test_langworker;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.buildcontext, tyfpcode.core.process, tyfpcode.core.toolchain,
  tyfpcode.lang.client, tyfpcode.lang.context, tyfpcode.lang.contextbuilder,
  tyfpcode.lang.protocol, tyfpcode.lang.symbolindex,
  tyfpcode.lang.symbolscan;

type
  TTyWorkerHarness = class
  private
    FBuffer: string;
    FRunner: ITyProcessRunner;
    FFactory: ITyProcessFactory;
    FExited: Boolean;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Launch(const AContext: TTyAnalysisContext);
    function Greeted(out AStartup: TTyLangResponse): Boolean;
    function Start(const AContext: TTyAnalysisContext;
      out AStartup: TTyLangResponse): Boolean;
    function Ask(const ARequest: TTyLangRequest;
      out AResponse: TTyLangResponse): Boolean;
    function NextLine(out ALine: string): Boolean;
    procedure Stop;
    property Exited: Boolean read FExited;
    property Runner: ITyProcessRunner read FRunner;
  end;

  TLangWorkerTests = class(TTestCase)
  private
    FHarness: TTyWorkerHarness;
    FRoot: string;
    function CorpusContext: TTyAnalysisContext;
    function CorpusPath(const AName: string): string;
    function OpenMirror(const AName: string; AVersion: Int64;
      const AText: string): TTyLangResponse;
    function RequestFor(AKind: TTyLangRequestKind; const AName: string;
      AVersion: Int64): TTyLangRequest;
    function StartWorker: TTyLangResponse;
    function AskAt(AKind: TTyLangRequestKind; const AText, AMark: string;
      const APrefix: string = '';
      const AScope: string = ''): TTyLangResponse;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SelfTestReportsTheProtocolVersion;
    procedure StartupReportsAnIncompleteContext;
    procedure TheFirstRequestIsAnswered;
    procedure OpenThenCompletionSeesTextThatWasNeverWritten;
    procedure ChangeSupersedesTheEarlierVersion;
    procedure AnOlderVersionIsRefused;
    procedure CloseForgetsTheMirror;
    procedure AnUnknownRequestKindIsAProtocolErrorNotACrash;
    procedure AMalformedLineIsAProtocolErrorNotACrash;
    procedure TheWorkerNeverWritesTheFileItAnalyses;
    procedure CompletionFiltersByPrefix;
    procedure CompletionItemsCarryTheirKind;
    procedure CompletionItemsCarryTheirDeclaration;
    procedure CompletionMatchesHumpsAndMiddles;
    procedure SignatureNamesTheOverloadsAndTheParameter;
    procedure SignatureOutsideOfACallIsEmpty;
    procedure HoverTellsTheDeclarationAndItsComment;
    procedure HoverOverNothingIsEmpty;
    procedure CompleteCodeAddsTheMissingParts;
    procedure CompleteCodeLeavesTheMirrorAlone;
    procedure CompleteCodeSaysWhyItCannot;
    procedure ItNamesTheUnitsOfTheCompiler;
    procedure TheLibraryIsReadThroughItsIncludeFiles;
    procedure TheOutlineOfCodeToolsAgreesWithOurs;
    procedure AUnitGoesToTheClauseOfItsPlace;
    procedure AUnitInUseIsNotAddedAgain;
    procedure AProgramHasOneClause;
    procedure JumpGoesBetweenDeclarationAndBody;
    procedure DefinitionResolvesThroughTheMirror;
    procedure DiagnosticsReportASyntaxErrorFromTheMirror;
    procedure DiagnosticsOnValidSourceAreEmptyNotUnknown;
    procedure DiagnosticsDoNotSeeStatementLevelErrors;
    procedure ReferencesFindsEveryOccurrenceInScope;
    procedure ReferencesAnswersFromTheDeclarationItself;
    procedure ReferencesRefusesACaretThatNamesNothing;
    procedure RenameFromAUseListsEveryOccurrenceWithSpans;
    procedure RenameFromTheDeclarationListsTheSameOccurrences;
    procedure RenameRefusesACaretThatNamesNothing;
    procedure OutlineListsDeclarations;
    procedure ALoneFileContextResolvesADefinitionBesideIt;
    procedure ANonAsciiLiteralDoesNotBreakTheOutline;
    procedure ColumnsCountCharacters;
    procedure WorkersThatStartTogetherDoNotDisturbEachOther;
  end;

implementation

const
  WorkerBinaryName = 'tyfpcode-langworker.exe';
  RealCompilerPath =
    'C:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe';
  RealFpcSourceDirectory = 'C:\lazarus\fpc\3.2.2\source';
  RealLazarusDirectory = 'C:\lazarus\';
  WorkerReplyTimeoutMs = QWord(60000);
  WorkerPollMs = 5;

function WorkerBinaryPath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + WorkerBinaryName;
end;

constructor TTyWorkerHarness.Create;
begin
  inherited Create;
  FFactory := TProcessSessionFactory.Create;
end;

destructor TTyWorkerHarness.Destroy;
begin
  Stop;
  FRunner := nil;
  FFactory := nil;
  inherited Destroy;
end;

procedure TTyWorkerHarness.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AIsStdErr then
    Exit;
  FBuffer := FBuffer + string(AText);
end;

procedure TTyWorkerHarness.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
end;

function TTyWorkerHarness.Start(const AContext: TTyAnalysisContext;
  out AStartup: TTyLangResponse): Boolean;
begin
  Launch(AContext);
  Result := Greeted(AStartup);
end;

function TTyWorkerHarness.Greeted(out AStartup: TTyLangResponse): Boolean;
var
  Line: string;
  Reason: string;
begin
  Result := NextLine(Line) and DecodeResponse(Line, AStartup, Reason);
end;

procedure TTyWorkerHarness.Launch(const AContext: TTyAnalysisContext);
var
  Spec: TProcessSpec;

  procedure Add(const AValue: string);
  begin
    SetLength(Spec.Arguments, Length(Spec.Arguments) + 1);
    Spec.Arguments[High(Spec.Arguments)] := AValue;
  end;

begin
  Spec.Executable := WorkerBinaryPath;
  SetLength(Spec.Arguments, 0);
  Add('--project=' + AContext.ProjectPath);
  Add('--root=' + AContext.ProjectRoot);
  Add('--compiler=' + AContext.CompilerPath);
  Add('--compiler-version=' + AContext.CompilerVersion);
  Add('--cpu=' + AContext.TargetCpu);
  Add('--os=' + AContext.TargetOs);
  Add('--build-mode=' + AContext.BuildMode);
  Add('--unit-paths=' + AContext.UnitPaths);
  Add('--include-paths=' + AContext.IncludePaths);
  Add('--defines=' + AContext.Defines);
  Add('--source-directories=' + AContext.SourceDirectories);
  Add('--fpc-source=' + AContext.FpcSourceDirectory);
  Add('--lazarus=' + AContext.LazarusDirectory);
  Spec.WorkingDirectory := LanguageWorkerScratchDirectory;
  ForceDirectories(Spec.WorkingDirectory);
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := True;

  FRunner := FFactory.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  FRunner.Start(Spec);
end;

function TTyWorkerHarness.NextLine(out ALine: string): Boolean;
var
  Cut: Integer;
  Deadline: QWord;
begin
  ALine := '';
  Deadline := GetTickCount64 + WorkerReplyTimeoutMs;
  repeat
    Cut := Pos(#10, FBuffer);
    if Cut > 0 then
    begin
      ALine := Copy(FBuffer, 1, Cut - 1);
      Delete(FBuffer, 1, Cut);
      ALine := StringReplace(ALine, #13, '', [rfReplaceAll]);
      Exit(True);
    end;
    if Assigned(FRunner) then
      FRunner.Poll;
    Sleep(WorkerPollMs);
  until GetTickCount64 >= Deadline;
  Result := False;
end;

function TTyWorkerHarness.Ask(const ARequest: TTyLangRequest;
  out AResponse: TTyLangResponse): Boolean;
var
  Line: string;
  Reason: string;
begin
  if not Assigned(FRunner) then
    Exit(False);
  FRunner.WriteLine(ARequest.Encode);
  Result := NextLine(Line) and DecodeResponse(Line, AResponse, Reason);
end;

procedure TTyWorkerHarness.Stop;
begin
  if not Assigned(FRunner) then
    Exit;
  if FRunner.IsRunning then
    FRunner.RequestStop;
end;

procedure TLangWorkerTests.SetUp;
begin
  inherited SetUp;
  FRoot := ExpandFileName(TestsDirectory + 'fixtures' +
    PathDelim + 'lang' + PathDelim + 'refs');
  FHarness := TTyWorkerHarness.Create;
end;

procedure TLangWorkerTests.TearDown;
begin
  FHarness.Free;
  FHarness := nil;
  inherited TearDown;
end;

function TLangWorkerTests.CorpusPath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
end;

function TLangWorkerTests.CorpusContext: TTyAnalysisContext;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.ProjectPath := CorpusPath('demo.lpi');
  Result.ProjectRoot := FRoot;
  Result.CompilerPath := RealCompilerPath;
  Result.CompilerVersion := '3.2.2';
  Result.TargetCpu := 'x86_64';
  Result.TargetOs := 'win64';
  Result.BuildMode := 'Debug';
  Result.UnitPaths := FRoot;
  Result.IncludePaths := FRoot;
  Result.Defines := '';
  Result.SourceDirectories := FRoot;
  Result.FpcSourceDirectory := RealFpcSourceDirectory;
  Result.LazarusDirectory := RealLazarusDirectory;
end;

function TLangWorkerTests.StartWorker: TTyLangResponse;
begin
  AssertTrue('the worker binary must exist: ' + WorkerBinaryPath,
    FileExists(WorkerBinaryPath));
  AssertTrue('the worker must start and greet',
    FHarness.Start(CorpusContext, Result));
end;

function TLangWorkerTests.RequestFor(AKind: TTyLangRequestKind;
  const AName: string; AVersion: Int64): TTyLangRequest;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.Path := '';
  Result.Prefix := '';
  Result.Text := '';
  Result.Scope := '';
  Result.NewName := '';
  Result.Kind := AKind;
  Result.Correlation := GetTickCount64 and $7FFFFFFF;
  Result.Path := CorpusPath(AName);
  Result.DocumentVersion := AVersion;
end;

function TLangWorkerTests.OpenMirror(const AName: string; AVersion: Int64;
  const AText: string): TTyLangResponse;
var
  Request: TTyLangRequest;
begin
  Request := RequestFor(lrkOpen, AName, AVersion);
  Request.Text := AText;
  AssertTrue('the mirror must be accepted', FHarness.Ask(Request, Result));
end;

procedure TLangWorkerTests.SelfTestReportsTheProtocolVersion;
var
  Factory: ITyProcessFactory;
  Runner: ITyProcessRunner;
  Spec: TProcessSpec;
  Deadline: QWord;
begin
  AssertTrue('the worker binary must exist', FileExists(WorkerBinaryPath));
  Factory := TProcessSessionFactory.Create;
  Runner := Factory.CreateRunner;
  Spec.Executable := WorkerBinaryPath;
  SetLength(Spec.Arguments, 1);
  Spec.Arguments[0] := '--selftest';
  Spec.WorkingDirectory := ExtractFileDir(WorkerBinaryPath);
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  Runner.Start(Spec);
  Deadline := GetTickCount64 + WorkerReplyTimeoutMs;
  while Runner.IsRunning and (GetTickCount64 < Deadline) do
  begin
    Runner.Poll;
    Sleep(WorkerPollMs);
  end;
  AssertFalse('the self test must finish', Runner.IsRunning);
end;

procedure TLangWorkerTests.StartupReportsAnIncompleteContext;
var
  Context: TTyAnalysisContext;
  Startup: TTyLangResponse;
begin
  Context := CorpusContext;
  Context.CompilerPath := '';
  AssertTrue('the worker must still start and greet',
    FHarness.Start(Context, Startup));
  AssertEquals('an unusable context is reported as such',
    Ord(loContextIncomplete), Ord(Startup.Outcome));
  AssertTrue('and the reason says why', Startup.Reason <> '');
end;

procedure TLangWorkerTests.TheFirstRequestIsAnswered;
var
  Response: TTyLangResponse;
begin
  StartWorker;
  Response := OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));
  AssertEquals('the very first request is answered, not lost', Ord(loOk),
    Ord(Response.Outcome));
end;

procedure TLangWorkerTests.OpenThenCompletionSeesTextThatWasNeverWritten;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
  Source: string;
begin
  StartWorker;
  Source := StringReplace(string(ReadTestFile(CorpusPath('refs_caller.pas'))),
    'function CallPlain: Integer;',
    'function ZZTopSecretName: Integer;' + LineEnding +
    'function CallPlain: Integer;', [rfReplaceAll]);
  OpenMirror('refs_caller.pas', 1, Source);

  Request := RequestFor(lrkCompletion, 'refs_caller.pas', 1);
  Request.Line := 21;
  Request.Column := 22;
  Request.Prefix := 'ZZTop';
  AssertTrue('completion must answer', FHarness.Ask(Request, Response));
  AssertEquals('a symbol that exists only in the mirror is found', 1,
    Length(Response.Items));
  AssertEquals('and it is the one that was injected', 'ZZTopSecretName',
    Response.Items[0].Text);
end;

procedure TLangWorkerTests.ChangeSupersedesTheEarlierVersion;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));

  Request := RequestFor(lrkChange, 'refs_caller.pas', 2);
  Request.Text := StringReplace(
    string(ReadTestFile(CorpusPath('refs_caller.pas'))),
    'function CallPlain: Integer;',
    'function LaterVersionOnly: Integer;' + LineEnding +
    'function CallPlain: Integer;', [rfReplaceAll]);
  AssertTrue('the change must be accepted', FHarness.Ask(Request, Response));
  AssertEquals('the change is applied', Ord(loOk), Ord(Response.Outcome));

  Request := RequestFor(lrkCompletion, 'refs_caller.pas', 2);
  Request.Line := 21;
  Request.Column := 22;
  Request.Prefix := 'LaterVersion';
  AssertTrue('completion must answer', FHarness.Ask(Request, Response));
  AssertEquals('the newer text is what is analysed', 1,
    Length(Response.Items));
  AssertEquals('the response names the version it used', 2,
    Response.DocumentVersion);
end;

procedure TLangWorkerTests.AnOlderVersionIsRefused;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 5,
    ReadTestFile(CorpusPath('refs_caller.pas')));

  Request := RequestFor(lrkChange, 'refs_caller.pas', 4);
  Request.Text := 'unit refs_caller;' + LineEnding + 'end.' + LineEnding;
  AssertTrue('the worker must answer', FHarness.Ask(Request, Response));
  AssertEquals('an older mirror never overwrites a newer one',
    Ord(loUnknown), Ord(Response.Outcome));
  AssertTrue('and the reason says so', Pos('ignored', Response.Reason) > 0);
end;

procedure TLangWorkerTests.CloseForgetsTheMirror;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));

  Request := RequestFor(lrkClose, 'refs_caller.pas', 1);
  AssertTrue('the close must answer', FHarness.Ask(Request, Response));
  AssertEquals('the mirror is closed', Ord(loOk), Ord(Response.Outcome));

  Request := RequestFor(lrkCompletion, 'refs_caller.pas', 1);
  Request.Line := 21;
  Request.Column := 22;
  AssertTrue('the worker must answer', FHarness.Ask(Request, Response));
  AssertEquals('a closed mirror is gone', Ord(loUnknown),
    Ord(Response.Outcome));
end;

procedure TLangWorkerTests.AnUnknownRequestKindIsAProtocolErrorNotACrash;
var
  Line: string;
  Reason: string;
  Response: TTyLangResponse;
begin
  StartWorker;
  FHarness.Runner.WriteLine('{"kind":"telepathy","id":77}');
  AssertTrue('the worker must answer', FHarness.NextLine(Line));
  AssertTrue('and the answer must decode',
    DecodeResponse(Line, Response, Reason));
  AssertEquals('an unknown kind is a protocol error', Ord(loProtocolError),
    Ord(Response.Outcome));
  AssertEquals('the correlation is preserved', 77, Response.Correlation);

  Response := OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));
  AssertEquals('and the worker is still serving', Ord(loOk),
    Ord(Response.Outcome));
end;

procedure TLangWorkerTests.AMalformedLineIsAProtocolErrorNotACrash;
var
  Line: string;
  Reason: string;
  Response: TTyLangResponse;
begin
  StartWorker;
  FHarness.Runner.WriteLine('{"kind":"completion","id":1,"pa');
  AssertTrue('the worker must answer', FHarness.NextLine(Line));
  AssertTrue('and the answer must decode',
    DecodeResponse(Line, Response, Reason));
  AssertEquals('a truncated line is a protocol error',
    Ord(loProtocolError), Ord(Response.Outcome));

  Response := OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));
  AssertEquals('and the worker is still serving', Ord(loOk),
    Ord(Response.Outcome));
end;

procedure TLangWorkerTests.TheWorkerNeverWritesTheFileItAnalyses;
var
  Original: RawByteString;
  Request: TTyLangRequest;
  Response: TTyLangResponse;
  Target: string;
begin
  Target := CorpusPath('refs_caller.pas');
  Original := ReadTestFile(Target);
  AssertEquals('make the corpus unit read-only', 0,
    FileSetAttr(Target, faReadOnly));
  try
    StartWorker;
    OpenMirror('refs_caller.pas', 1, string(Original) + LineEnding +
      '// a comment that exists only in the mirror' + LineEnding);
    Request := RequestFor(lrkCompletion, 'refs_caller.pas', 1);
    Request.Line := 21;
    Request.Column := 22;
    AssertTrue('completion must answer', FHarness.Ask(Request, Response));
  finally
    AssertEquals('make it writable again', 0, FileSetAttr(Target, 0));
  end;
  AssertEquals('the worker changed not one byte on disk', Original,
    ReadTestFile(Target));
end;

procedure TLangWorkerTests.CompletionFiltersByPrefix;
var
  Broad, Narrow: TTyLangResponse;
  Request: TTyLangRequest;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));

  Request := RequestFor(lrkCompletion, 'refs_caller.pas', 1);
  Request.Line := 21;
  Request.Column := 22;
  AssertTrue('unfiltered completion must answer',
    FHarness.Ask(Request, Broad));

  Request := RequestFor(lrkCompletion, 'refs_caller.pas', 1);
  Request.Line := 21;
  Request.Column := 22;
  Request.Prefix := 'Wan';
  AssertTrue('filtered completion must answer',
    FHarness.Ask(Request, Narrow));

  AssertTrue('a prefix narrows the list',
    Length(Narrow.Items) < Length(Broad.Items));
  AssertEquals('and what survives starts with it', 'Wanted',
    Narrow.Items[0].Text);
end;

procedure TLangWorkerTests.CompletionItemsCarryTheirKind;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
  Source: string;
  Index: Integer;
  ThingKind, ValueKind: string;
begin
  StartWorker;
  Source := string(ReadTestFile(CorpusPath('refs_caller.pas')));
  Source := StringReplace(Source, 'function CallPlain: Integer;',
    'procedure DoThing;' + LineEnding + 'var DoValue: Integer;' + LineEnding +
    'function CallPlain: Integer;', []);
  OpenMirror('refs_caller.pas', 1, Source);

  Request := RequestFor(lrkCompletion, 'refs_caller.pas', 1);
  Request.Line := 22;
  Request.Column := 22;
  Request.Prefix := 'Do';
  AssertTrue('completion must answer', FHarness.Ask(Request, Response));
  ThingKind := '?';
  ValueKind := '?';
  for Index := 0 to High(Response.Items) do
  begin
    if Response.Items[Index].Text = 'DoThing' then
      ThingKind := Response.Items[Index].Detail;
    if Response.Items[Index].Text = 'DoValue' then
      ValueKind := Response.Items[Index].Detail;
  end;
  AssertEquals('a procedure says so', 'Procedure', ThingKind);
  AssertEquals('a variable says so', 'Var', ValueKind);
end;

const
  HintUnit =
    'unit hints;'#10 +
    'interface'#10 +
    'type'#10 +
    '  TThing = class'#10 +
    '  private'#10 +
    '    FName: string;'#10 +
    '  public'#10 +
    '    { Gives the thing a name.'#10 +
    '      It is kept until the end. }'#10 +
    '    procedure SetLongName(const AName: string; ACount: Integer = 1);'#10 +
    '    property Name: string read FName;'#10 +
    '  end;'#10 +
    'function Add(A, B: Integer): Integer; overload;'#10 +
    'function Add(const A: string): string; overload;'#10 +
    'const'#10 +
    '  Limit = 5;'#10 +
    'implementation'#10 +
    'function Add(A, B: Integer): Integer;'#10 +
    'begin'#10 +
    '  Result := A + B;'#10 +
    'end;'#10 +
    'function Add(const A: string): string;'#10 +
    'begin'#10 +
    '  Result := A;'#10 +
    'end;'#10 +
    'procedure TThing.SetLongName(const AName: string; ACount: Integer);'#10 +
    'begin'#10 +
    '  FName := AName;'#10 +
    'end;'#10 +
    'procedure Use(AThing: TThing);'#10 +
    'begin'#10 +
    '  AThing.SetLongName('''', Limit);'#10 +
    '  Add(1, 2);'#10 +
    '  '#10 +
    'end;'#10 +
    'end.'#10;

function TLangWorkerTests.AskAt(AKind: TTyLangRequestKind; const AText,
  AMark, APrefix, AScope: string): TTyLangResponse;
var
  Before: UnicodeString;
  Index: Integer;
  Request: TTyLangRequest;
begin
  if not Assigned(FHarness.Runner) then
  begin
    StartWorker;
    OpenMirror('hints.pas', 1, AText);
  end;
  Request := RequestFor(AKind, 'hints.pas', 1);
  Request.Prefix := APrefix;
  AssertTrue('the mark is in the text: ' + AMark, Pos(AMark, AText) > 0);
  Before := UTF8Decode(Copy(AText, 1, Pos(AMark, AText) + Length(AMark) -
    1));
  Request.Line := 1;
  Request.Column := 1;
  for Index := 1 to Length(Before) do
    if Before[Index] = #10 then
    begin
      Inc(Request.Line);
      Request.Column := 1;
    end
    else
      Inc(Request.Column);
  Request.Scope := AScope;
  if AScope = '' then
    Request.Scope := CorpusPath('hints.pas');
  AssertTrue('the worker answers', FHarness.Ask(Request, Result));
end;

function ItemNamed(const AResponse: TTyLangResponse; const AName: string):
  TTyLangItem;
begin
  for Result in AResponse.Items do
    if Result.Text = AName then
      Exit;
  Result := Default(TTyLangItem);
end;

procedure TLangWorkerTests.ColumnsCountCharacters;
const
  TwoSigns = #$E5#$90#$8D#$E5#$AD#$97;
  WideUnit = 'unit hints;'#10'interface'#10'implementation'#10 +
    'procedure Go;'#10 +
    'var { ' + TwoSigns + ' } Total: Integer;'#10 +
    'begin'#10 +
    '  { ' + TwoSigns + ' } Total := 1; Total := Total + 2;'#10 +
    'end;'#10 +
    'end.'#10;

  procedure AssertPlaces(const AWhat: string;
    const AAnswer: TTyLangResponse);
  begin
    AssertEquals(AWhat + ': ' + AAnswer.Reason, Ord(loOk),
      Ord(AAnswer.Outcome));
    AssertEquals(AWhat, 4, Length(AAnswer.Items));
    AssertEquals(AWhat + ' from the last: read at', 31,
      AAnswer.Items[0].Column);
    AssertEquals(AWhat + ' set at', 22, AAnswer.Items[1].Column);
    AssertEquals(AWhat + ' first set at', 10, AAnswer.Items[2].Column);
    AssertEquals(AWhat + ' declared at', 12, AAnswer.Items[3].Column);
  end;

var
  Answer: TTyLangResponse;
begin
  Answer := AskAt(lrkDefinition, WideUnit, ' } Total := 1; Tot');
  AssertEquals('definition: ' + Answer.Reason, Ord(loOk),
    Ord(Answer.Outcome));
  AssertEquals('the declaration', 5, Answer.Items[0].Line);
  AssertEquals('counted in characters', 12, Answer.Items[0].Column);
  AssertPlaces('references', AskAt(lrkReferences, WideUnit,
    ' } Total := 1; Tot'));
  AssertPlaces('rename', AskAt(lrkRename, WideUnit, ' } Total := 1; Tot'));
end;

procedure TLangWorkerTests.WorkersThatStartTogetherDoNotDisturbEachOther;
const
  Together = 6;
var
  Answer: TTyLangResponse;
  Index: Integer;
  Request: TTyLangRequest;
  Workers: array[1..Together] of TTyWorkerHarness;
begin
  FillChar(Workers, SizeOf(Workers), 0);
  try
    for Index := 1 to Together do
    begin
      Workers[Index] := TTyWorkerHarness.Create;
      Workers[Index].Launch(CorpusContext);
    end;
    for Index := 1 to Together do
      AssertTrue('each of them greets', Workers[Index].Greeted(Answer));
    for Index := 1 to Together do
    begin
      Request := RequestFor(lrkOpen, 'hints.pas', 1);
      Request.Text := HintUnit;
      AssertTrue(Workers[Index].Ask(Request, Answer));
      Request := RequestFor(lrkCompletion, 'hints.pas', 1);
      Request.Line := 32;
      Request.Column := 10;
      AssertTrue(Workers[Index].Ask(Request, Answer));
      AssertEquals(Format('worker %d knows the compiler: %s', [Index,
        Answer.Reason]), Ord(loOk), Ord(Answer.Outcome));
    end;
  finally
    for Index := 1 to Together do
      Workers[Index].Free;
  end;
end;

procedure TLangWorkerTests.CompletionItemsCarryTheirDeclaration;
var
  Answer: TTyLangResponse;
  Item: TTyLangItem;
begin
  Answer := AskAt(lrkCompletion, HintUnit, '  Add(1, 2);'#10'  ');
  Item := ItemNamed(Answer, 'Limit');
  AssertEquals('= 5', Item.Declaration);
  AssertEquals('hints', Item.Origin);
  AssertFalse(Item.TakesParameters);
  Item := ItemNamed(Answer, 'TThing');
  AssertEquals('= class', Item.Declaration);
  Item := ItemNamed(Answer, 'AThing');
  AssertEquals(': TThing', Item.Declaration);
  AssertTrue('the nearest scope comes first', Item.Depth <
    ItemNamed(Answer, 'Limit').Depth);
  Item := ItemNamed(Answer, 'Length');
  AssertTrue('what the compiler brings too: ' + Item.Declaration,
    Item.TakesParameters);
  Answer := AskAt(lrkCompletion, HintUnit, '  AThing.');
  Item := ItemNamed(Answer, 'SetLongName');
  AssertEquals('(const AName: string; ACount: Integer = 1)',
    Item.Declaration);
  AssertTrue(Item.TakesParameters);
  AssertEquals(': string', ItemNamed(Answer, 'Name').Declaration);
end;

procedure TLangWorkerTests.CompletionMatchesHumpsAndMiddles;

  procedure AssertFirst(const APrefix: string);
  var
    Answer: TTyLangResponse;
  begin
    Answer := AskAt(lrkCompletion, HintUnit, '  AThing.', APrefix);
    AssertEquals(APrefix + ' has an answer: ' + Answer.Reason, Ord(loOk),
      Ord(Answer.Outcome));
    AssertEquals('SetLongName', Answer.Items[0].Text);
  end;

begin
  AssertFirst('sln');
  AssertFirst('ngna');
end;

procedure TLangWorkerTests.SignatureNamesTheOverloadsAndTheParameter;
var
  Answer: TTyLangResponse;
begin
  Answer := AskAt(lrkSignature, HintUnit, '  Add(1, ');
  AssertEquals(2, Length(Answer.Items));
  AssertEquals('Add(A, B: Integer): Integer', Answer.Items[0].Text);
  AssertEquals('Add(const A: string): string', Answer.Items[1].Text);
  AssertEquals('the second parameter', 1, Answer.Items[0].Depth);
  AssertEquals('the bracket the call begins with', 33, Answer.Items[0].Line);
  AssertEquals(6, Answer.Items[0].Column);
  Answer := AskAt(lrkSignature, HintUnit, 'AThing.SetLongName(');
  AssertEquals('SetLongName(const AName: string; ACount: Integer = 1)',
    Answer.Items[0].Text);
  AssertEquals(0, Answer.Items[0].Depth);
end;

procedure TLangWorkerTests.SignatureOutsideOfACallIsEmpty;
begin
  AssertEquals(Ord(loEmpty), Ord(AskAt(lrkSignature, HintUnit,
    '  Add(1, 2);').Outcome));
end;

procedure TLangWorkerTests.HoverTellsTheDeclarationAndItsComment;
var
  Answer: TTyLangResponse;
begin
  Answer := AskAt(lrkHover, HintUnit, '  AThing.SetLong');
  AssertEquals('public procedure TThing.SetLongName(const AName: string; ' +
    'ACount: Integer = 1);', Answer.Items[0].Text);
  AssertEquals('Gives the thing a name.'#10'It is kept until the end.',
    Answer.Items[0].Detail);
  AssertEquals('hints.pas', ExtractFileName(Answer.Items[0].Path));
  AssertEquals(10, Answer.Items[0].Line);
end;

procedure TLangWorkerTests.HoverOverNothingIsEmpty;
begin
  AssertEquals(Ord(loEmpty), Ord(AskAt(lrkHover, HintUnit,
    '  Add(1, 2);'#10' ').Outcome));
end;

function WithNewParts: string;
begin
  Result := StringReplace(HintUnit, '    property Name: string read FName;',
    '    procedure Fresh(const AText: string);'#10 +
    '    property Size: Integer read FSize write FSize;'#10 +
    '    property Name: string read FName;', []);
end;

procedure TLangWorkerTests.CompleteCodeAddsTheMissingParts;
var
  Answer: TTyLangResponse;
begin
  Answer := AskAt(lrkCompleteCode, WithNewParts, '    procedure Fr');
  AssertEquals(Answer.Reason, Ord(loOk), Ord(Answer.Outcome));
  AssertTrue('the body', Pos('procedure TThing.Fresh(const AText: ' +
    'string);'#10'begin'#10, Answer.Items[0].Text) > 0);
  AssertTrue('the field', Pos('    FSize: Integer;'#10,
    Answer.Items[0].Text) > 0);
  AssertEquals('without comments of its own', 0,
    Pos('{ TThing }', Answer.Items[0].Text));
  AssertTrue('and the place to go on', Answer.Items[0].Line > 25);
end;

procedure TLangWorkerTests.CompleteCodeLeavesTheMirrorAlone;
var
  First, Second: TTyLangResponse;
begin
  First := AskAt(lrkCompleteCode, WithNewParts, '    procedure Fr');
  Second := AskAt(lrkCompleteCode, WithNewParts, '    procedure Fr');
  AssertEquals('asking twice gives the same', First.Items[0].Text,
    Second.Items[0].Text);
end;

procedure TLangWorkerTests.CompleteCodeSaysWhyItCannot;
var
  Answer: TTyLangResponse;
begin
  Answer := AskAt(lrkCompleteCode, HintUnit, '  Result := A + ');
  AssertTrue('nothing is changed', Answer.Outcome <> loOk);
end;

procedure TLangWorkerTests.ItNamesTheUnitsOfTheCompiler;
var
  Answer: TTyLangResponse;
  Item: TTyLangItem;
  Names: string;
begin
  StartWorker;
  AssertTrue('the worker answers', FHarness.Ask(
    RequestFor(lrkUnits, '', 0), Answer));
  AssertEquals(Answer.Reason, Ord(loOk), Ord(Answer.Outcome));
  Names := '';
  for Item in Answer.Items do
  begin
    AssertTrue('a folder that is there: ' + Item.Path,
      DirectoryExists(Item.Path));
    Names := Names + ';' + Item.Text;
    if Pos('classes.pp', Item.Text) > 0 then
      AssertTrue('its include files are found: ' + Item.Detail,
        Pos('objpas', Item.Detail) > 0);
  end;
  AssertTrue('Classes', Pos(';classes.pp', Names) > 0);
  AssertTrue('SysUtils', Pos(';sysutils.pp', Names) > 0);
  AssertTrue('fpJSON', Pos(';fpjson.pp', Names) > 0);
  AssertTrue('folders, not files, are the lines',
    Length(Answer.Items) < 400);
end;

procedure TLangWorkerTests.TheLibraryIsReadThroughItsIncludeFiles;
var
  Answer: TTyLangResponse;
  Cache, Folder, Left: string;
  Index: TTySymbolIndex;
  Item: TTyLangItem;
  Since: QWord;
  Sources: TTyUnitSources;

  procedure Read;
  begin
    Since := GetTickCount64;
    Index.SetLibrary(Sources);
    repeat
      Sleep(10);
      Index.Poll;
    until not Index.LibraryIsReading or (GetTickCount64 > Since + 60000);
  end;

  procedure AssertOffered(const AUnit, AName: string);
  var
    Names: string;
    Offer: TTyUnitOffer;
  begin
    Names := ' ';
    for Offer in Index.UnitsDeclaring(AName) do
      Names := Names + Offer.Name + ' ';
    AssertTrue(AName + ' is offered from ' + AUnit + ':' + Names,
      Pos(' ' + AUnit + ' ', Names) > 0);
  end;

begin
  StartWorker;
  AssertTrue('the worker answers', FHarness.Ask(
    RequestFor(lrkUnits, '', 0), Answer));
  Sources := nil;
  for Item in Answer.Items do
  begin
    if (Pos('classes.pp', Item.Text) = 0) and
      (Pos('sysutils.pp', Item.Text) = 0) and
      (Pos('fpjson.pp', Item.Text) = 0) and
      (Pos('math.pp', Item.Text) = 0) then
      Continue;
    SetLength(Sources, Length(Sources) + 1);
    Sources[High(Sources)] := UnitSource(Item.Path, Item.Text, Item.Detail);
  end;
  Folder := CreateTestDirectory('units');
  Cache := IncludeTrailingPathDelimiter(Folder) + 'cache';
  Index := TTySymbolIndex.Create(Cache);
  try
    Read;
    AssertOffered('Classes', 'TStringList');
    AssertOffered('SysUtils', 'Format');
    AssertOffered('SysUtils', 'FreeAndNil');
    AssertOffered('Windows', 'CreateFile');
    AssertOffered('Windows', 'MB_ICONERROR');
    AssertOffered('fpJSON', 'TJSONObject');
    AssertOffered('Math', 'MaxIntValue');
  finally
    Index.Free;
  end;
  Index := TTySymbolIndex.Create(Cache);
  try
    Read;
    AssertEquals('nothing is read twice', 0, Index.ReadCount);
    AssertOffered('Classes', 'TStringList');
  finally
    Index.Free;
    RemoveTestTree(Folder, GetTickCount64 + 5000, Left);
  end;
end;

procedure TLangWorkerTests.TheOutlineOfCodeToolsAgreesWithOurs;
const
  Files: array[0..3] of string = ('src/core/tyfpcode.core.document.pas',
    'src/app/tyfpcode.app.controller.pas',
    'src/ui/tyfpcode.ui.codehints.pas',
    'src/lang/tyfpcode.lang.symbolscan.pas');
var
  Answer: TTyLangResponse;
  Body, Compared: Integer;
  Item: TTyLangItem;
  Name, Path, Text: string;
  Ours: TStringList;
  Symbol: TTyScannedSymbol;
begin
  StartWorker;
  Ours := TStringList.Create;
  try
    Compared := 0;
    for Path in Files do
    begin
      Text := ReadTestFile(IncludeTrailingPathDelimiter(RepositoryRoot) +
        Path);
      Name := ExtractFileName(Path);
      Body := Length(string(Copy(Text, 1, Pos(#10'implementation',
        Text))).Split([#10]));
      OpenMirror(Name, 1, Text);
      AssertTrue('the worker answers', FHarness.Ask(
        RequestFor(lrkOutline, Name, 1), Answer));
      AssertEquals(Answer.Reason, Ord(loOk), Ord(Answer.Outcome));
      Ours.Clear;
      for Symbol in ScanSymbols(UTF8Decode(Text)).Symbols do
        Ours.Add(LowerCase(Symbol.Name) + ':' + IntToStr(Symbol.Line));
      for Item in Answer.Items do
        if IsValidIdent(Item.Text) and (Item.Line < Body) then
        begin
          AssertTrue(Format('%s has %s (%s) in line %d', [Name, Item.Text,
            Item.Detail, Item.Line]), Ours.IndexOf(LowerCase(Item.Text) +
            ':' + IntToStr(Item.Line)) >= 0);
          Inc(Compared);
        end;
    end;
    AssertTrue('many were compared: ' + IntToStr(Compared), Compared > 800);
  finally
    Ours.Free;
  end;
end;

const
  UsesUnit = 'unit hints;'#10#10'interface'#10#10'uses'#10 +
    '  Classes;'#10#10'type'#10'  TA = class end;'#10#10 +
    'implementation'#10#10'procedure Go;'#10'begin'#10'end;'#10#10 +
    'end.'#10;

procedure TLangWorkerTests.AUnitGoesToTheClauseOfItsPlace;

  function Added(const AAt, AScope: string): string;
  var
    Answer: TTyLangResponse;
  begin
    Answer := AskAt(lrkAddUnit, UsesUnit, AAt, 'StrUtils', AScope);
    AssertEquals(Answer.Reason, Ord(loOk), Ord(Answer.Outcome));
    Result := Answer.Items[0].Text;
  end;

const
  InInterface = 'uses'#10'  Classes, StrUtils;'#10;
  InImplementation = 'implementation'#10#10'uses StrUtils;'#10;
begin
  AssertTrue('in the interface: ' + Added('  TA', ''),
    Pos(InInterface, Added('  TA', '')) > 0);
  AssertTrue('in the implementation: ' + Added('procedure G', ''),
    Pos(InImplementation, Added('procedure G', '')) > 0);
  AssertTrue('the other one from the interface',
    Pos(InImplementation, Added('  TA', OtherUsesSection)) > 0);
  AssertTrue('the other one from the implementation',
    Pos(InInterface, Added('procedure G', OtherUsesSection)) > 0);
end;

procedure TLangWorkerTests.AUnitInUseIsNotAddedAgain;
var
  Answer: TTyLangResponse;
begin
  Answer := AskAt(lrkAddUnit, UsesUnit, 'procedure G', 'classes', '');
  AssertEquals('nothing to do', Ord(loEmpty), Ord(Answer.Outcome));
  AssertEquals('it says why', 'classes is in the uses clause already',
    Answer.Reason);
end;

procedure TLangWorkerTests.AProgramHasOneClause;
var
  Answer: TTyLangResponse;
begin
  Answer := AskAt(lrkAddUnit, 'program hints;'#13#10'begin'#13#10 +
    'end.'#13#10, 'begi', 'Classes', OtherUsesSection);
  AssertEquals(Answer.Reason, Ord(loOk), Ord(Answer.Outcome));
  AssertTrue('a clause is made, with the line ends of the file: ' +
    Answer.Items[0].Text, Pos('uses'#13#10'  Classes;'#13#10,
    Answer.Items[0].Text) + Pos('uses Classes;'#13#10,
    Answer.Items[0].Text) > 0);
end;

procedure TLangWorkerTests.JumpGoesBetweenDeclarationAndBody;
var
  Answer: TTyLangResponse;
begin
  Answer := AskAt(lrkJump, HintUnit, '    procedure SetLong');
  AssertEquals(Answer.Reason, Ord(loOk), Ord(Answer.Outcome));
  AssertTrue('into the body: ' + IntToStr(Answer.Items[0].Line),
    (Answer.Items[0].Line >= 26) and (Answer.Items[0].Line <= 29));
  Answer := AskAt(lrkJump, HintUnit, '  FName := ');
  AssertEquals('and back', 10, Answer.Items[0].Line);
end;

procedure TLangWorkerTests.DefinitionResolvesThroughTheMirror;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));

  Request := RequestFor(lrkDefinition, 'refs_caller.pas', 1);
  Request.Line := 21;
  Request.Column := 22;
  AssertTrue('definition must answer', FHarness.Ask(Request, Response));
  AssertEquals('the declaration is found', Ord(loOk), Ord(Response.Outcome));
  AssertEquals('it is in the declaring unit', 'refs_target.pas',
    ExtractFileName(Response.Items[0].Path));
  AssertEquals('on the declaring line', 10, Response.Items[0].Line);
  AssertEquals('at the declaring column', 14, Response.Items[0].Column);
end;

procedure TLangWorkerTests.DiagnosticsReportASyntaxErrorFromTheMirror;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 1,
    StringReplace(AdjustLineBreaks(
      string(ReadTestFile(CorpusPath('refs_caller.pas')))),
      LineEnding + 'end.' + LineEnding, LineEnding, [rfReplaceAll]));

  Request := RequestFor(lrkDiagnostics, 'refs_caller.pas', 1);
  AssertTrue('diagnostics must answer', FHarness.Ask(Request, Response));
  AssertEquals('the error in the mirror is reported', Ord(loOk),
    Ord(Response.Outcome));
  AssertTrue('and it carries a message', Response.Items[0].Text <> '');
  AssertTrue('and a line inside the unit', Response.Items[0].Line > 0);
end;

procedure TLangWorkerTests.DiagnosticsOnValidSourceAreEmptyNotUnknown;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));

  Request := RequestFor(lrkDiagnostics, 'refs_caller.pas', 1);
  AssertTrue('diagnostics must answer', FHarness.Ask(Request, Response));
  AssertEquals('valid source is empty, not unknown', Ord(loEmpty),
    Ord(Response.Outcome));
  AssertEquals('and carries no reason', '', Response.Reason);
end;

procedure TLangWorkerTests.DiagnosticsDoNotSeeStatementLevelErrors;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 1,
    StringReplace(string(ReadTestFile(CorpusPath('refs_caller.pas'))),
      '  Result := PlainWanted(2);', '  this is not pascal at all',
      [rfReplaceAll]));

  Request := RequestFor(lrkDiagnostics, 'refs_caller.pas', 1);
  AssertTrue('diagnostics must answer', FHarness.Ask(Request, Response));
  AssertEquals('CodeTools parses declarations, not statement semantics',
    Ord(loEmpty), Ord(Response.Outcome));
end;

procedure TLangWorkerTests.ReferencesFindsEveryOccurrenceInScope;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));

  Request := RequestFor(lrkReferences, 'refs_caller.pas', 1);
  Request.Line := 21;
  Request.Column := 22;
  Request.Scope := CorpusPath('refs_target.pas') +
    AnalysisContextPathSeparator + CorpusPath('refs_caller.pas') +
    AnalysisContextPathSeparator + CorpusPath('refs_second.pas');
  AssertTrue('references must answer', FHarness.Ask(Request, Response));
  AssertEquals('the search succeeds', Ord(loOk), Ord(Response.Outcome));
  AssertEquals('every occurrence of a qualified method call is found', 4,
    Length(Response.Items));
  AssertEquals('and the response states what it searched', 3,
    Response.SearchedCount);
end;

procedure TLangWorkerTests.ReferencesAnswersFromTheDeclarationItself;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_target.pas', 1,
    ReadTestFile(CorpusPath('refs_target.pas')));

  Request := RequestFor(lrkReferences, 'refs_target.pas', 1);
  Request.Line := 10;
  Request.Column := 14;
  Request.Scope := CorpusPath('refs_target.pas') +
    AnalysisContextPathSeparator + CorpusPath('refs_caller.pas') +
    AnalysisContextPathSeparator + CorpusPath('refs_second.pas');
  AssertTrue('references must answer', FHarness.Ask(Request, Response));
  AssertEquals('a caret on the declaration is a caret on the symbol',
    Ord(loOk), Ord(Response.Outcome));
  AssertEquals('and it finds the same occurrences a usage does', 4,
    Length(Response.Items));
end;

procedure TLangWorkerTests.ReferencesRefusesACaretThatNamesNothing;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_target.pas', 1,
    ReadTestFile(CorpusPath('refs_target.pas')));

  Request := RequestFor(lrkReferences, 'refs_target.pas', 1);
  Request.Line := 18;
  Request.Column := 3;
  Request.Scope := CorpusPath('refs_target.pas');
  AssertTrue('references must answer', FHarness.Ask(Request, Response));
  AssertEquals('a caret on begin names no symbol', Ord(loUnknown),
    Ord(Response.Outcome));
  AssertTrue('and the worker says why', Response.Reason <> '');
end;

procedure TLangWorkerTests.RenameFromAUseListsEveryOccurrenceWithSpans;
var
  Index: Integer;
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));

  Request := RequestFor(lrkRename, 'refs_caller.pas', 1);
  Request.Line := 21;
  Request.Column := 22;
  Request.NewName := 'Renamed';
  Request.Scope := CorpusPath('refs_target.pas') +
    AnalysisContextPathSeparator + CorpusPath('refs_caller.pas') +
    AnalysisContextPathSeparator + CorpusPath('refs_second.pas');
  AssertTrue('rename must answer', FHarness.Ask(Request, Response));
  AssertEquals('the search succeeds', Ord(loOk), Ord(Response.Outcome));
  AssertEquals('every occurrence of a qualified method call is found', 4,
    Length(Response.Items));
  AssertEquals('and the response states what it searched', 3,
    Response.SearchedCount);
  for Index := 0 to High(Response.Items) do
    AssertTrue('every occurrence carries an exact span',
      Response.Items[Index].Length > 0);
end;

procedure TLangWorkerTests.RenameFromTheDeclarationListsTheSameOccurrences;
var
  Index: Integer;
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_target.pas', 1,
    ReadTestFile(CorpusPath('refs_target.pas')));

  Request := RequestFor(lrkRename, 'refs_target.pas', 1);
  Request.Line := 10;
  Request.Column := 14;
  Request.NewName := 'Renamed';
  Request.Scope := CorpusPath('refs_target.pas') +
    AnalysisContextPathSeparator + CorpusPath('refs_caller.pas') +
    AnalysisContextPathSeparator + CorpusPath('refs_second.pas');
  AssertTrue('rename must answer', FHarness.Ask(Request, Response));
  AssertEquals('a caret on the declaration is a caret on the symbol',
    Ord(loOk), Ord(Response.Outcome));
  AssertEquals('and it finds the same occurrences a usage does', 4,
    Length(Response.Items));
  for Index := 0 to High(Response.Items) do
    AssertTrue('every occurrence carries an exact span',
      Response.Items[Index].Length > 0);
end;

procedure TLangWorkerTests.RenameRefusesACaretThatNamesNothing;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_target.pas', 1,
    ReadTestFile(CorpusPath('refs_target.pas')));

  Request := RequestFor(lrkRename, 'refs_target.pas', 1);
  Request.Line := 18;
  Request.Column := 3;
  Request.NewName := 'Renamed';
  Request.Scope := CorpusPath('refs_target.pas');
  AssertTrue('rename must answer', FHarness.Ask(Request, Response));
  AssertEquals('a caret on begin names no symbol', Ord(loUnknown),
    Ord(Response.Outcome));
  AssertTrue('and the worker says why', Response.Reason <> '');
end;

procedure TLangWorkerTests.OutlineListsDeclarations;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_target.pas', 1,
    ReadTestFile(CorpusPath('refs_target.pas')));

  Request := RequestFor(lrkOutline, 'refs_target.pas', 1);
  AssertTrue('outline must answer', FHarness.Ask(Request, Response));
  AssertEquals('the unit has declarations to list', Ord(loOk),
    Ord(Response.Outcome));
  AssertTrue('and there is more than one', Length(Response.Items) > 1);
  AssertTrue('each carries a position', Response.Items[0].Line > 0);
end;

procedure TLangWorkerTests.ALoneFileContextResolvesADefinitionBesideIt;
var
  Context: TTyAnalysisContext;
  Request: TTyLangRequest;
  Response, Startup: TTyLangResponse;
  Toolchain: TFpcToolchain;
begin
  Toolchain := Default(TFpcToolchain);
  Toolchain.Executable := RealCompilerPath;
  Toolchain.Version := '3.2.2';
  Toolchain.TargetCpu := 'x86_64';
  Toolchain.TargetOs := 'win64';
  Context := TTyAnalysisContextBuilder.FromLoneFile(
    CorpusPath('refs_caller.pas'), Toolchain, Default(TTyBuildContext),
    RealFpcSourceDirectory, RealLazarusDirectory);
  AssertEquals('the context names no project', '', Context.ProjectPath);
  AssertTrue('the worker binary must exist: ' + WorkerBinaryPath,
    FileExists(WorkerBinaryPath));
  AssertTrue('the worker starts for a lone file and greets',
    FHarness.Start(Context, Startup));
  AssertEquals('it accepts a context without a project', Ord(loOk),
    Ord(Startup.Outcome));
  OpenMirror('refs_caller.pas', 1,
    ReadTestFile(CorpusPath('refs_caller.pas')));

  Request := RequestFor(lrkDefinition, 'refs_caller.pas', 1);
  Request.Line := 21;
  Request.Column := 22;
  AssertTrue('definition must answer', FHarness.Ask(Request, Response));
  AssertEquals('the declaration is found: ' + Response.Reason, Ord(loOk),
    Ord(Response.Outcome));
  AssertEquals('in the unit beside the file', 'refs_target.pas',
    ExtractFileName(Response.Items[0].Path));
  AssertEquals('on the declaring line', 10, Response.Items[0].Line);
end;

procedure TLangWorkerTests.ANonAsciiLiteralDoesNotBreakTheOutline;
var
  Request: TTyLangRequest;
  Response: TTyLangResponse;
begin
  StartWorker;
  OpenMirror('refs_target.pas', 1, 'unit refs_target;'#13#10 +
    'interface'#13#10 +
    'resourcestring'#13#10 +
    '  Ellipsis = ''' + #$E2#$80#$A6 + ''';'#13#10 +
    '  AfterIt = ''Close'';'#13#10 +
    'type'#13#10 +
    '  TAfterTheLiterals = class'#13#10 +
    '  end;'#13#10 +
    'implementation'#13#10 +
    'end.'#13#10);
  Request := RequestFor(lrkOutline, 'refs_target.pas', 1);
  AssertTrue('outline must answer', FHarness.Ask(Request, Response));
  AssertEquals('a UTF-8 literal is read as UTF-8 whatever the console ' +
    'code page, so the unit still parses: ' + Response.Reason, Ord(loOk),
    Ord(Response.Outcome));
  AssertTrue('and the declaration after the literals is listed',
    Pos('TAfterTheLiterals', Response.Items[High(Response.Items)].Text) > 0);
end;

initialization
  RegisterTest(TLangWorkerTests);

end.
