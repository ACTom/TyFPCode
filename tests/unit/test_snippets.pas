unit test_snippets;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.create.manifest, tyfpcode.create.plan,
  tyfpcode.create.snippet, tyfpcode.create.scaffold,
  tyfpcode.ui.snippetkeys, test_support;

type
  TSnippetTests = class(TTestCase)
  private
    FRoot: string;
    function DocPath: string;
    function TargetDir: string;
    procedure WriteDoc(const ABytes: RawByteString);
    function LoadDoc: TTyDocument;
    function CollectFiles(const ADir: string): TStringList;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ExpansionLandsAsDocumentText;
    procedure CaretOutsideDocumentRefuses;
    procedure TabStopNavigationStaysInsideInsertedRange;
    procedure LinkedPlaceholderEditPropagatesAsDocumentEdit;
    procedure ExternalEditEndsSessionPredictably;
    procedure RetreatAcceptAndCancelEndSession;
    procedure ChoiceExpansionLandsFirstItemWithList;
    procedure ChoosingPropagatesToMirrorsVersioned;
    procedure OffListChoiceRefusesWithoutEditing;
    procedure NavigationReachesChoiceStopAndPlainKeepsZeroChoices;
    procedure SurroundWrapsSelectionWithPrefixAndSuffix;
    procedure SurroundKeepsPlaceholdersAndChoicesBesideMarker;
    procedure EmptySelectionRefusesWithoutEditing;
    procedure OutOfRangeSelectionRefusesWithoutEditing;
    procedure MarkerFreeBodyStillExpandsAtCaret;
    procedure SurroundWithoutMarkerRefusesNamingIt;
    procedure ContextNamesTheInterfaceSection;
    procedure ContextNamesTheImplementationSection;
    procedure ContextNamesTheProgramMain;
    procedure CatalogListsOnlyApplicableSnippets;
    procedure DynamicUnitNameExpandsSanitized;
    procedure DynamicFileNameExpandsBare;
    procedure UnknownDynamicNameStaysLiteral;
    procedure ProcedureNameInsideMethodExpandsToMethodName;
    procedure ProcedureNameLandsNearestNameWithParamsStripped;
    procedure BareProcedureNameExpandsWithoutParens;
    procedure AddSemicolonAppendsWhenMissing;
    procedure AddSemicolonSkipsWhenPresent;
    procedure BareAddSemicolonExpands;
    procedure UpperMapsParameterToCasedText;
    procedure LowerMapsParameterToCasedText;
    procedure BareUpperStaysLiteral;
    procedure UnclosedLowerStaysLiteral;
    procedure UniqueNameFreeBaseLandsUnchanged;
    procedure UniqueNameTakenBaseGainsNumericSuffix;
    procedure BareUniqueNameStaysLiteral;
    procedure UnclosedUniqueNameStaysLiteral;
    procedure WordAtCursorInsideWordLandsThatWord;
    procedure WordAtCursorOnWhitespaceLandsEmpty;
    procedure WordAtCursorParenFormResolves;
    procedure UnclosedWordAtCursorStaysLiteral;
    procedure AddMissingEndInsertsWhenMissing;
    procedure AddMissingEndSuppressesWhenPresent;
    procedure BareAddMissingEndInserts;
    procedure UnclosedAddMissingEndStaysLiteral;
    procedure SurroundComposesRegistryWithSelection;
    procedure DciImportListsBothTriggers;
    procedure DciImportStripsAttributesKeepsCaret;
    procedure DciMalformedHeaderIgnored;
    procedure DciEmptyReturnsZero;
    procedure ImportedParamsExpandAsNumberedDefaults;
    procedure ImportedCaretLandsFinalStop;
    procedure UnknownImportedTriggerRefusesWithoutEditing;
    procedure UnclosedParamMarkerStaysLiteral;
    procedure ImportedSyncNumericMirrorsFirstValue;
    procedure ImportedSyncBareMirrorsByValue;
    procedure ImportedSyncDefaultStripsToBase;
    procedure UnclosedSyncParamStaysLiteral;
    procedure PrevWordIndexedLandsRotatedWords;
    procedure PrevWordZeroLandsTriggerWord;
    procedure BarePrevWordStaysLiteral;
    procedure UnclosedPrevWordStaysLiteral;
    procedure ClockDateFormattedLandsShapedDate;
    procedure ClockTimeBareLandsNonEmpty;
    procedure ClockDateTimeFormattedLandsShapedStamp;
    procedure ClockUnclosedDateStaysLiteral;
    procedure SandboxRefusalsNameTheMissingCapability;
    procedure SelectionInSurroundExpandsToSelectedText;
    procedure SelectionParenFormExpandsInSurround;
    procedure SelectionWithoutSelectionStaysLiteral;
    procedure PasteWithCarriedTextExpandsToClipboardText;
    procedure PasteParenFormExpandsInPaste;
    procedure PasteWithoutCarriedTextStaysLiteral;
    procedure MultiCaretConsistentInOneContextReportsTrue;
    procedure MultiCaretMixedContextsRefusesNamingCaret;
    procedure MultiCaretOutsideDocumentRefusesNamingCaret;
    procedure MultiCaretEmptySetRefuses;
    procedure MultiCaretInsertLandsBodyAtBothCaretsInOneEdit;
    procedure MultiCaretInsertMixedContextsRefusesNamingCaret;
    procedure MultiCaretInsertPlaceholderBodyRefusesNamingLimit;
    procedure MultiCaretInsertEmptySetRefuses;
    procedure MultiCaretPasteLandsCarriedTextAtBothCaretsInOneEdit;
    procedure MultiCaretPasteMixedContextsRefusesNamingCaret;
    procedure MultiCaretPastePlaceholderBodyRefusesNamingLimit;
    procedure MultiCaretPasteEmptySetRefuses;
    procedure MultiCaretSessionsTrackDefaultsAtBothCaretsInOneEdit;
    procedure MultiCaretSiblingEditEndsSiblingOnVersionMismatch;
    procedure MultiCaretSessionsMixedContextsRefuseWithNoSessions;
    procedure MultiCaretSessionsPlaceholderFreeBodyReturnsInactiveSessions;
    procedure MultiCaretSessionsEmptySetRefuses;
    procedure MultiCaretJointAdvanceMovesBothSessionsToSecondStop;
    procedure MultiCaretJointRetreatReturnsBothSessionsToFirstStop;
    procedure MultiCaretJointAdvanceWithDeadSiblingRefusesNamingSession;
    procedure MultiCaretJointNavigationEmptySetRefuses;
    procedure MultiCaretJointChoiceDriverTakesWhileSiblingEnds;
    procedure MultiCaretJointChoiceOffListRefusesWithoutEditing;
    procedure MultiCaretJointChoiceStaleSetRefusesNamingSession;
    procedure MultiCaretJointChoiceEmptySetRefuses;
    procedure MultiCaretJointEditDriverTakesWhileSiblingEnds;
    procedure MultiCaretJointEditStaleSetRefusesNamingSession;
    procedure MultiCaretJointEditDeadSiblingRefusesNamingSession;
    procedure MultiCaretJointEditEmptySetRefuses;
    procedure MultiCaretJointAcceptBothEndKeepingTextAndVersion;
    procedure MultiCaretJointAcceptNilEntryRefusesNamingSession;
    procedure MultiCaretJointAcceptEmptySetRefuses;
    procedure MultiCaretJointCancelDriverCancelsWhileSiblingEnds;
    procedure MultiCaretJointCancelStaleSetRefusesNamingSession;
    procedure MultiCaretJointCancelEmptySetRefuses;
    procedure ScaffoldOutputIsAlwaysAPlan;
    procedure ScaffoldInvalidInputRefusesWithoutWriting;
    procedure DefaultSeedNilRefuses;
    procedure DefaultSeedLandsThreeTriggers;
    procedure DefaultSeedSecondRunKeepsCount;
    procedure DefaultSeedWordExpandsEndToEnd;
    procedure RegisteredContextKeepsBodyAfterImport;
    procedure RegisteredContextListsOnlyAtInterface;
    procedure RegisteredContextExpandsImportedBody;
    procedure FreshSeedCountsStayUnchanged;
  end;

implementation

procedure TSnippetTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-snippet-');
end;

procedure TSnippetTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the snippet temp directory is removed: ' +
    FailedPath, Removed);
end;

function TSnippetTests.DocPath: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'demo.pas';
end;

function TSnippetTests.TargetDir: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'target';
end;

procedure TSnippetTests.WriteDoc(const ABytes: RawByteString);
begin
  WriteTestFile(DocPath, ABytes);
end;

function TSnippetTests.LoadDoc: TTyDocument;
begin
  Result := TTyDocument.Load(DocPath);
end;

function TSnippetTests.CollectFiles(const ADir: string): TStringList;
var
  Info: TSearchRec;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile,
    Info) <> 0 then
    Exit;
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      if (Info.Attr and faDirectory) = 0 then
        Result.Add(Info.Name);
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
end;

procedure TSnippetTests.ExpansionLandsAsDocumentText;
var
  Doc: TTyDocument;
  Error: string;
  Files: TStringList;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'program demo;'#10'begin'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    AssertTrue('a fresh document starts at version zero',
      Doc.Version = 0);
    Session := TTySnippetSession.Create(Doc, Length(Doc.Text) + 1,
      'WriteLn(''hi'');');
    try
      AssertTrue('a plain expansion applies', Session.Expand(Error));
      AssertTrue('the expansion lands as document text',
        Pos('WriteLn(''hi'');', string(Doc.Text)) > 0);
      AssertTrue('the expansion is a versioned document edit',
        Doc.Version = 1);
      AssertEquals('the expansion never writes the file',
        Original, ReadTestFile(DocPath));
      AssertFalse('a body without tab stops leaves no session',
        Session.IsActive);
      AssertEquals('the caret rests at the end of the insertion',
        Session.InsertedStart + Session.InsertedLength,
        Session.CaretOffset);
      Files := CollectFiles(FRoot);
      try
        AssertEquals('the session writes no arbitrary files', 1,
          Files.Count);
      finally
        Files.Free;
      end;
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.CaretOutsideDocumentRefuses;
var
  Before: UnicodeString;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('unit a;'#10'interface'#10'implementation'#10'end.'#10);
  Doc := LoadDoc;
  try
    Before := Doc.Text;
    Session := TTySnippetSession.Create(Doc, 0, 'WriteLn;');
    try
      AssertFalse('a caret before the document refuses',
        Session.Expand(Error));
      AssertTrue('the refusal names the caret position',
        Pos('outside the document', Error) > 0);
    finally
      Session.Free;
    end;
    Session := TTySnippetSession.Create(Doc, Length(Doc.Text) + 2,
      'WriteLn;');
    try
      AssertFalse('a caret past the document refuses',
        Session.Expand(Error));
      AssertTrue('the past-end refusal names the caret position',
        Pos('outside the document', Error) > 0);
    finally
      Session.Free;
    end;
    AssertTrue('a refused expansion edits no text',
      Doc.Text = Before);
    AssertTrue('a refused expansion bumps no version',
      Doc.Version = 0);
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.TabStopNavigationStaysInsideInsertedRange;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Lo, Hi: Integer;
  Session: TTySnippetSession;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'for ${1:i} := 0 to ${2:n} do begin $0 end');
    try
      AssertTrue('the tabbed expansion applies',
        Session.Expand(Error));
      AssertEquals('three tab stops parse in order', 3,
        Session.PlaceholderCount);
      AssertEquals('the first stop is active', 1,
        Session.ActiveNumber);
      AssertEquals('the caret starts on the first stop',
        Session.Placeholders[0].Start, Session.CaretOffset);
      Lo := Session.InsertedStart;
      Hi := Session.InsertedStart + Session.InsertedLength;
      AssertTrue('the first caret stays inside the document edit',
        (Session.CaretOffset >= Lo) and (Session.CaretOffset <= Hi));
      TextBefore := Doc.Text;
      VersionBefore := Doc.Version;
      AssertTrue('tab advances to the second stop',
        Session.Advance(Error));
      AssertEquals('the second stop is active', 2,
        Session.ActiveNumber);
      AssertEquals('the caret lands on the second stop',
        Session.Placeholders[1].Start, Session.CaretOffset);
      AssertTrue('navigation edits no text', Doc.Text = TextBefore);
      AssertTrue('navigation bumps no version',
        Doc.Version = VersionBefore);
      AssertTrue('tab advances to the final stop',
        Session.Advance(Error));
      AssertEquals('the final stop is active', 0,
        Session.ActiveNumber);
      AssertTrue('the final caret stays inside the document edit',
        (Session.CaretOffset >= Lo) and (Session.CaretOffset <= Hi));
      AssertTrue('tab past the final stop accepts the session',
        Session.Advance(Error));
      AssertFalse('the session ends after the final stop',
        Session.IsActive);
      AssertEquals('the caret rests at the end of the insertion',
        Hi, Session.CaretOffset);
      AssertEquals('accepting navigation writes no file',
        TextBefore, Doc.Text);
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.LinkedPlaceholderEditPropagatesAsDocumentEdit;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Files: TStringList;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      '${1:Name} := ${1:Name};');
    try
      AssertTrue('the linked expansion applies',
        Session.Expand(Error));
      AssertTrue('both mirrors expand with the default',
        Pos('Name := Name;', string(Doc.Text)) > 0);
      AssertEquals('linked mirrors form one tab stop', 1,
        Session.PlaceholderCount);
      AssertTrue('the linked edit applies as a document edit',
        Session.EditPlaceholder('Value', Error));
      AssertTrue('every mirror carries the edited value',
        Pos('Value := Value;', string(Doc.Text)) > 0);
      AssertTrue('no stale mirror survives',
        Pos('Name', string(Doc.Text)) = 0);
      AssertTrue('the linked edit is a versioned document edit',
        Doc.Version = 2);
      AssertTrue('the edited caret stays inside the document edit',
        (Session.CaretOffset >= Session.InsertedStart) and
        (Session.CaretOffset <= Session.InsertedStart +
        Session.InsertedLength));
      Files := CollectFiles(FRoot);
      try
        AssertEquals('a linked edit writes no arbitrary files', 1,
          Files.Count);
      finally
        Files.Free;
      end;
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ExternalEditEndsSessionPredictably;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'WriteLn(${1:''hi''});');
    try
      AssertTrue('the guarded expansion applies',
        Session.Expand(Error));
      Doc.ReplaceText('externally replaced'#10);
      AssertFalse('navigation after an external edit refuses',
        Session.Advance(Error));
      AssertTrue('the navigation refusal names the version',
        Pos('version', LowerCase(Error)) > 0);
      AssertFalse('a placeholder edit after an external edit refuses',
        Session.EditPlaceholder('x', Error));
      AssertTrue('the edit refusal names the version',
        Pos('version', LowerCase(Error)) > 0);
      AssertFalse('a conflicting edit ends the session',
        Session.IsActive);
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.RetreatAcceptAndCancelEndSession;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: UnicodeString;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Original := Doc.Text;
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      '${1:first} ${2:second}');
    try
      AssertTrue('the two-stop expansion applies',
        Session.Expand(Error));
      AssertTrue('tab reaches the second stop',
        Session.Advance(Error));
      AssertEquals('the second stop is active', 2,
        Session.ActiveNumber);
      AssertTrue('shift-tab returns to the first stop',
        Session.Retreat(Error));
      AssertEquals('the first stop is active again', 1,
        Session.ActiveNumber);
      Session.Accept;
      AssertFalse('accepting ends the session', Session.IsActive);
      AssertTrue('accepting keeps the expanded text',
        Pos('first second', string(Doc.Text)) > 0);
    finally
      Session.Free;
    end;
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret, '${1:x};');
    try
      AssertTrue('a second expansion applies',
        Session.Expand(Error));
      AssertTrue('cancel removes the inserted text',
        Session.Cancel(Error));
      AssertFalse('cancel ends the session', Session.IsActive);
      AssertTrue('cancel restores the prior document text',
        Pos('x;', string(Doc.Text)) = 0);
      AssertEquals('cancel writes no file behind the document',
        Original, UnicodeString(ReadTestFile(DocPath)));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.SandboxRefusalsNameTheMissingCapability;
var
  Error: string;
  Provider: TTyPascalUnitScaffold;
begin
  Provider := TTyPascalUnitScaffold.Create('scaffold.unit', '1.0',
    ScaffoldOrigin);
  try
    AssertFalse('a control handle refuses',
      Provider.RequestControl('MainForm', Error));
    AssertTrue('the control refusal names the capability',
      Pos(ScaffoldCapabilityControl, Error) > 0);
    AssertFalse('a buffer handle refuses',
      Provider.RequestBuffer('Editor', Error));
    AssertTrue('the buffer refusal names the capability',
      Pos(ScaffoldCapabilityBuffer, Error) > 0);
    AssertFalse('a project object refuses',
      Provider.RequestProject('Project', Error));
    AssertTrue('the project refusal names the capability',
      Pos(ScaffoldCapabilityProject, Error) > 0);
    AssertFalse('an unrestricted directory handle refuses',
      Provider.RequestDirectory('C:\work', Error));
    AssertTrue('the directory refusal names the capability',
      Pos(ScaffoldCapabilityDirectory, Error) > 0);
    AssertFalse('the sandbox itself refuses controls',
      Provider.Sandbox.RequestControl('MainForm', Error));
    AssertTrue('the sandbox refusal names the capability',
      Pos(ScaffoldCapabilityControl, Error) > 0);
  finally
    Provider.Free;
  end;
end;

procedure TSnippetTests.SelectionInSurroundExpandsToSelectedText;
var
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  SelStart: Integer;
  Session: TTySnippetSession;
begin
  Original := 'begin X end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    SelStart := Pos('X', string(Doc.Text));
    AssertTrue('the fixture names a selection', SelStart > 0);
    Session := TTySnippetSession.Create(Doc, SelStart,
      '[$Selection]');
    try
      AssertTrue('the selection surround applies: ' + Error,
        Session.Surround(SelStart, Length('X'), Error));
      AssertTrue('the selection lands inside the expansion',
        Pos('[X]', string(Doc.Text)) > 0);
      AssertTrue('no raw selection token survives',
        Pos('$Selection', string(Doc.Text)) = 0);
      AssertTrue('the selection surround is a versioned edit',
        Doc.Version = 1);
      AssertEquals('the selection expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.SelectionParenFormExpandsInSurround;
var
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  SelStart: Integer;
  Session: TTySnippetSession;
begin
  Original := 'begin X end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    SelStart := Pos('X', string(Doc.Text));
    AssertTrue('the fixture names a selection', SelStart > 0);
    Session := TTySnippetSession.Create(Doc, SelStart,
      '[$Selection()]');
    try
      AssertTrue('the paren selection surround applies: ' + Error,
        Session.Surround(SelStart, Length('X'), Error));
      AssertTrue('the paren selection lands inside the expansion',
        Pos('[X]', string(Doc.Text)) > 0);
      AssertTrue('no raw paren selection token survives',
        Pos('$Selection', string(Doc.Text)) = 0);
      AssertTrue('the paren selection surround is versioned',
        Doc.Version = 1);
      AssertEquals('the paren expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.SelectionWithoutSelectionStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      '[$Selection]');
    try
      AssertTrue('the selection-free expansion applies',
        Session.Expand(Error));
      AssertTrue('a missing selection keeps the literal',
        Pos('$Selection', string(Doc.Text)) > 0);
      AssertTrue('the literal expansion is versioned',
        Doc.Version = 1);
      AssertEquals('the literal expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.PasteWithCarriedTextExpandsToClipboardText;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      '[$Paste]');
    try
      AssertTrue('the carried paste expansion applies: ' + Error,
        Session.ExpandWithPaste('Clip;', Error));
      AssertTrue('the carried text lands inside the expansion',
        Pos('[Clip;]', string(Doc.Text)) > 0);
      AssertTrue('no raw paste token survives',
        Pos('$Paste', string(Doc.Text)) = 0);
      AssertTrue('the paste expansion is a versioned edit',
        Doc.Version = 1);
      AssertEquals('the paste expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.PasteParenFormExpandsInPaste;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      '[$Paste()]');
    try
      AssertTrue('the paren paste expansion applies: ' + Error,
        Session.ExpandWithPaste('Clip;', Error));
      AssertTrue('the paren paste lands inside the expansion',
        Pos('[Clip;]', string(Doc.Text)) > 0);
      AssertTrue('no raw paren paste token survives',
        Pos('$Paste', string(Doc.Text)) = 0);
      AssertTrue('the paren paste expansion is versioned',
        Doc.Version = 1);
      AssertEquals('the paren expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.PasteWithoutCarriedTextStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      '[$Paste]');
    try
      AssertTrue('the paste-free expansion applies',
        Session.Expand(Error));
      AssertTrue('a missing paste keeps the literal',
        Pos('$Paste', string(Doc.Text)) > 0);
      AssertTrue('the literal paste expansion is versioned',
        Doc.Version = 1);
      AssertEquals('the literal paste expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretConsistentInOneContextReportsTrue;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertTrue('one shared context reports consistent: ' + Error,
        Catalog.CheckMultiCaret(Doc, [CaretOne, CaretTwo], Error));
      AssertTrue('the consistent preview edits nothing',
        Doc.Version = 0);
      AssertEquals('the consistent preview writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretMixedContextsRefusesNamingCaret;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('uses Classes;', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertFalse('mixed contexts refuse the preview',
        Catalog.CheckMultiCaret(Doc, [CaretOne, CaretTwo], Error));
      AssertTrue('the refusal names caret 2: ' + Error,
        Pos('caret 2', Error) > 0);
      AssertTrue('the refused preview edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused preview writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretOutsideDocumentRefusesNamingCaret;
var
  CaretOne: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('uses Classes;', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertFalse('an outside caret refuses the preview',
        Catalog.CheckMultiCaret(Doc,
          [CaretOne, Length(Doc.Text) + 2], Error));
      AssertTrue('the refusal names caret 2: ' + Error,
        Pos('caret 2', Error) > 0);
      AssertTrue('the refused preview edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused preview writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretEmptySetRefuses;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      AssertFalse('an empty caret set refuses the preview',
        Catalog.CheckMultiCaret(Doc, [], Error));
      AssertTrue('the refusal names the missing carets: ' + Error,
        Pos('at least one caret', Error) > 0);
      AssertTrue('the refused preview edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused preview writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretInsertLandsBodyAtBothCaretsInOneEdit;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  First: Integer;
  Original: RawByteString;
  Second: Integer;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertTrue('one body lands at both carets: ' + Error,
        Catalog.InsertAtCarets(Doc, 'WriteLn;',
          [CaretOne, CaretTwo], Error));
      First := Pos('WriteLn;implementation', string(Doc.Text));
      Second := Pos('WriteLn;end.', string(Doc.Text));
      AssertTrue('the body lands at the first caret', First > 0);
      AssertTrue('the body lands at the second caret', Second > 0);
      AssertTrue('both insertions land in one versioned edit',
        Doc.Version = 1);
      AssertEquals('the insertion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretInsertMixedContextsRefusesNamingCaret;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('uses Classes;', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertFalse('mixed contexts refuse the insertion',
        Catalog.InsertAtCarets(Doc, 'WriteLn;',
          [CaretOne, CaretTwo], Error));
      AssertTrue('the refusal names caret 2: ' + Error,
        Pos('caret 2', Error) > 0);
      AssertTrue('the refused insertion edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused insertion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretInsertPlaceholderBodyRefusesNamingLimit;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertFalse('a placeholder body refuses the insertion',
        Catalog.InsertAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Error));
      AssertTrue('the refusal names the placeholder limit: ' + Error,
        Pos('placeholder', Error) > 0);
      AssertTrue('the refused insertion edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused insertion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretInsertEmptySetRefuses;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      AssertFalse('an empty caret set refuses the insertion',
        Catalog.InsertAtCarets(Doc, 'WriteLn;', [], Error));
      AssertTrue('the refusal names the missing carets: ' + Error,
        Pos('at least one caret', Error) > 0);
      AssertTrue('the refused insertion edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused insertion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretPasteLandsCarriedTextAtBothCaretsInOneEdit;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  First: Integer;
  Original: RawByteString;
  Second: Integer;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertTrue('carried paste lands at both carets: ' + Error,
        Catalog.InsertAtCaretsWithPaste(Doc, 'clip is $Paste;',
          [CaretOne, CaretTwo], 'pasted', Error));
      First := Pos('clip is pasted;implementation', string(Doc.Text));
      Second := Pos('clip is pasted;end.', string(Doc.Text));
      AssertTrue('the carried text lands at the first caret', First > 0);
      AssertTrue('the carried text lands at the second caret', Second > 0);
      AssertTrue('both paste insertions land in one versioned edit',
        Doc.Version = 1);
      AssertEquals('the paste insertion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretPasteMixedContextsRefusesNamingCaret;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('uses Classes;', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertFalse('mixed contexts refuse the paste insertion',
        Catalog.InsertAtCaretsWithPaste(Doc, 'clip is $Paste;',
          [CaretOne, CaretTwo], 'pasted', Error));
      AssertTrue('the refusal names caret 2: ' + Error,
        Pos('caret 2', Error) > 0);
      AssertTrue('the refused paste insertion edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused paste insertion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretPastePlaceholderBodyRefusesNamingLimit;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertFalse('a placeholder body refuses the paste insertion',
        Catalog.InsertAtCaretsWithPaste(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], 'pasted', Error));
      AssertTrue('the refusal names the placeholder limit: ' + Error,
        Pos('placeholder', Error) > 0);
      AssertTrue('the refused paste insertion edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused paste insertion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretPasteEmptySetRefuses;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      AssertFalse('an empty caret set refuses the paste insertion',
        Catalog.InsertAtCaretsWithPaste(Doc, 'clip is $Paste;', [],
          'pasted', Error));
      AssertTrue('the refusal names the missing carets: ' + Error,
        Pos('at least one caret', Error) > 0);
      AssertTrue('the refused paste insertion edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused paste insertion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretSessionsTrackDefaultsAtBothCaretsInOneEdit;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Ranged: UnicodeString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the body lands at the first caret',
        Pos('WriteLn(x);implementation', string(Doc.Text)) > 0);
      AssertTrue('the body lands at the second caret',
        Pos('WriteLn(x);end.', string(Doc.Text)) > 0);
      for Index := 0 to 1 do
      begin
        AssertTrue('the session stays active', Sessions[Index].IsActive);
        AssertTrue('the session tracks one placeholder',
          Sessions[Index].PlaceholderCount = 1);
        Ranged := Copy(Doc.Text,
          Sessions[Index].Placeholders[0].Start,
          Sessions[Index].Placeholders[0].Length);
        AssertTrue('the tracked range names the default',
          Ranged = 'x');
      end;
      AssertTrue('the two sessions track different ranges',
        Sessions[0].InsertedStart <> Sessions[1].InsertedStart);
      AssertTrue('both sessions land in one versioned edit',
        Doc.Version = 1);
      AssertEquals('the expansion writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretSiblingEditEndsSiblingOnVersionMismatch;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the first session edits its placeholder',
        Sessions[0].EditPlaceholder('yz', Error));
      AssertTrue('the edited default lands as document text',
        Pos('WriteLn(yz);implementation', string(Doc.Text)) > 0);
      AssertFalse('the sibling session ends on the new version',
        Sessions[1].Advance(Error));
      AssertTrue('the sibling refusal names the version: ' + Error,
        Pos('version mismatch', Error) > 0);
      AssertTrue('the sibling edit is versioned', Doc.Version = 2);
      AssertEquals('the sibling edit writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretSessionsMixedContextsRefuseWithNoSessions;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('uses Classes;', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertFalse('mixed contexts refuse the session expansion',
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('the refusal names caret 2: ' + Error,
        Pos('caret 2', Error) > 0);
      AssertTrue('the refusal returns no sessions',
        Length(Sessions) = 0);
      AssertTrue('the refused expansion edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretSessionsPlaceholderFreeBodyReturnsInactiveSessions;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('a plain body expands at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn;',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the body lands at the first caret',
        Pos('WriteLn;implementation', string(Doc.Text)) > 0);
      AssertTrue('the body lands at the second caret',
        Pos('WriteLn;end.', string(Doc.Text)) > 0);
      for Index := 0 to 1 do
      begin
        AssertTrue('the plain session still expanded',
          Sessions[Index].WasExpanded);
        AssertFalse('the plain session holds no placeholder',
          Sessions[Index].IsActive);
        AssertTrue('the plain session names its range',
          Sessions[Index].InsertedLength = 8);
      end;
      AssertTrue('both landings share one versioned edit',
        Doc.Version = 1);
      AssertEquals('the plain expansion writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretSessionsEmptySetRefuses;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertFalse('an empty caret set refuses the session expansion',
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});', [], Sessions,
          Error));
      AssertTrue('the refusal names the missing carets: ' + Error,
        Pos('at least one caret', Error) > 0);
      AssertTrue('the refusal returns no sessions',
        Length(Sessions) = 0);
      AssertTrue('the refused expansion edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointAdvanceMovesBothSessionsToSecondStop;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x}, ${2:y});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      TextBefore := Doc.Text;
      VersionBefore := Doc.Version;
      AssertTrue('the joint advance moves both sessions: ' + Error,
        Catalog.AdvanceSessions(Sessions, Error));
      for Index := 0 to 1 do
      begin
        AssertEquals('the joint advance reaches the second stop', 2,
          Sessions[Index].ActiveNumber);
        AssertEquals('the joint caret lands on the second stop',
          Sessions[Index].Placeholders[1].Start,
          Sessions[Index].CaretOffset);
      end;
      AssertTrue('the joint advance edits no text',
        Doc.Text = TextBefore);
      AssertTrue('the joint advance bumps no version',
        Doc.Version = VersionBefore);
      AssertEquals('the joint advance writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointRetreatReturnsBothSessionsToFirstStop;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x}, ${2:y});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the joint advance moves both sessions: ' + Error,
        Catalog.AdvanceSessions(Sessions, Error));
      TextBefore := Doc.Text;
      VersionBefore := Doc.Version;
      AssertTrue('the joint retreat moves both sessions: ' + Error,
        Catalog.RetreatSessions(Sessions, Error));
      for Index := 0 to 1 do
      begin
        AssertEquals('the joint retreat returns to the first stop', 1,
          Sessions[Index].ActiveNumber);
        AssertEquals('the joint caret lands on the first stop',
          Sessions[Index].Placeholders[0].Start,
          Sessions[Index].CaretOffset);
      end;
      AssertTrue('the joint retreat edits no text',
        Doc.Text = TextBefore);
      AssertTrue('the joint retreat bumps no version',
        Doc.Version = VersionBefore);
      AssertEquals('the joint retreat writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointAdvanceWithDeadSiblingRefusesNamingSession;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x}, ${2:y});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the first session edits its placeholder',
        Sessions[0].EditPlaceholder('yz', Error));
      AssertFalse('the joint advance refuses with a dead sibling',
        Catalog.AdvanceSessions(Sessions, Error));
      AssertTrue('the refusal names the second session: ' + Error,
        Pos('session 2', LowerCase(Error)) > 0);
      AssertEquals('the driver keeps the first stop', 1,
        Sessions[0].ActiveNumber);
      AssertFalse('the dead sibling stays ended',
        Sessions[1].IsActive);
      AssertEquals('the refused advance writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointNavigationEmptySetRefuses;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertFalse('an empty session set refuses the joint advance',
        Catalog.AdvanceSessions(Sessions, Error));
      AssertTrue('the advance refusal names the missing sessions: ' + Error,
        Pos('at least one session', Error) > 0);
      AssertFalse('an empty session set refuses the joint retreat',
        Catalog.RetreatSessions(Sessions, Error));
      AssertTrue('the retreat refusal names the missing sessions: ' + Error,
        Pos('at least one session', Error) > 0);
      AssertTrue('the refused navigation edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused navigation writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointChoiceDriverTakesWhileSiblingEnds;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1|one,two|});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the first item lands at the first caret',
        Pos('WriteLn(one);implementation', string(Doc.Text)) > 0);
      AssertTrue('the first item lands at the second caret',
        Pos('WriteLn(one);end.', string(Doc.Text)) > 0);
      AssertFalse('a live sibling cannot follow the driver edit',
        Catalog.ChooseChoiceAtCarets(Sessions, 1, 'two', Error));
      AssertTrue('the refusal names the second session: ' + Error,
        Pos('session 2', LowerCase(Error)) > 0);
      AssertTrue('the driver takes the second item',
        Pos('WriteLn(two);implementation', string(Doc.Text)) > 0);
      AssertTrue('the ended sibling keeps the first item',
        Pos('WriteLn(one);end.', string(Doc.Text)) > 0);
      AssertTrue('the driver edit is a versioned document edit',
        Doc.Version = 2);
      AssertFalse('the ended sibling stays ended',
        Sessions[1].IsActive);
      AssertEquals('the refused choice writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointChoiceOffListRefusesWithoutEditing;
var
  Before: UnicodeString;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1|one,two|});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      Before := Doc.Text;
      VersionBefore := Doc.Version;
      AssertFalse('an off-list joint choice refuses',
        Catalog.ChooseChoiceAtCarets(Sessions, 1, 'three', Error));
      AssertTrue('the refusal names the first session: ' + Error,
        Pos('session 1', LowerCase(Error)) > 0);
      AssertTrue('a refused choice edits no text',
        Doc.Text = Before);
      AssertTrue('a refused choice bumps no version',
        Doc.Version = VersionBefore);
      AssertEquals('the refused choice writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointChoiceStaleSetRefusesNamingSession;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1|one,two,three|});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the unrelated edit lands as document text',
        Sessions[0].EditPlaceholder('three', Error));
      AssertTrue('the driver session stays version-current',
        Sessions[0].BaseVersion = Doc.Version);
      AssertFalse('the joint choice refuses on the stale set',
        Catalog.ChooseChoiceAtCarets(Sessions, 1, 'two', Error));
      AssertTrue('the refusal names the stale sibling: ' + Error,
        Pos('session 2', LowerCase(Error)) > 0);
      AssertTrue('the stale set keeps the edit version',
        Doc.Version = Sessions[0].BaseVersion);
      AssertTrue('the stale sibling keeps the first item',
        Pos('WriteLn(one);end.', string(Doc.Text)) > 0);
      AssertEquals('the refused choice writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointChoiceEmptySetRefuses;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertFalse('an empty session set refuses the joint choice',
        Catalog.ChooseChoiceAtCarets(Sessions, 1, 'two', Error));
      AssertTrue('the refusal names the missing sessions: ' + Error,
        Pos('at least one session', Error) > 0);
      AssertTrue('the refused choice edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused choice writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointEditDriverTakesWhileSiblingEnds;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the default lands at the first caret',
        Pos('WriteLn(x);implementation', string(Doc.Text)) > 0);
      AssertTrue('the default lands at the second caret',
        Pos('WriteLn(x);end.', string(Doc.Text)) > 0);
      AssertFalse('a live sibling cannot follow the driver edit',
        Catalog.EditPlaceholderAtCarets(Sessions, 'Value', Error));
      AssertTrue('the refusal names the second session: ' + Error,
        Pos('session 2', LowerCase(Error)) > 0);
      AssertTrue('the driver takes the value',
        Pos('WriteLn(Value);implementation', string(Doc.Text)) > 0);
      AssertTrue('the ended sibling keeps the default',
        Pos('WriteLn(x);end.', string(Doc.Text)) > 0);
      AssertTrue('the driver edit is a versioned document edit',
        Doc.Version = Sessions[0].BaseVersion);
      AssertFalse('the ended sibling stays ended',
        Sessions[1].IsActive);
      AssertEquals('the refused edit writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointEditStaleSetRefusesNamingSession;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the unrelated edit lands as document text',
        Sessions[0].EditPlaceholder('yz', Error));
      AssertTrue('the driver session stays version-current',
        Sessions[0].BaseVersion = Doc.Version);
      AssertFalse('the joint edit refuses on the stale set',
        Catalog.EditPlaceholderAtCarets(Sessions, 'Value', Error));
      AssertTrue('the refusal names the stale sibling: ' + Error,
        Pos('session 2', LowerCase(Error)) > 0);
      AssertTrue('the stale set keeps the driver version',
        Doc.Version = Sessions[0].BaseVersion);
      AssertTrue('the driver holds the joint value',
        Pos('WriteLn(Value);implementation', string(Doc.Text)) > 0);
      AssertTrue('the stale sibling keeps the default',
        Pos('WriteLn(x);end.', string(Doc.Text)) > 0);
      AssertEquals('the refused edit writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointEditDeadSiblingRefusesNamingSession;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      Sessions[1].Accept;
      AssertFalse('the sibling stays accepted',
        Sessions[1].IsActive);
      AssertFalse('the joint edit refuses on the dead sibling',
        Catalog.EditPlaceholderAtCarets(Sessions, 'Value', Error));
      AssertTrue('the refusal names the dead sibling: ' + Error,
        Pos('session 2', LowerCase(Error)) > 0);
      AssertTrue('the driver takes the value',
        Pos('WriteLn(Value);implementation', string(Doc.Text)) > 0);
      AssertTrue('the dead sibling keeps the default',
        Pos('WriteLn(x);end.', string(Doc.Text)) > 0);
      AssertTrue('the driver edit is a versioned document edit',
        Doc.Version = Sessions[0].BaseVersion);
      AssertEquals('the refused edit writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointEditEmptySetRefuses;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertFalse('an empty session set refuses the joint edit',
        Catalog.EditPlaceholderAtCarets(Sessions, 'Value', Error));
      AssertTrue('the refusal names the missing sessions: ' + Error,
        Pos('at least one session', Error) > 0);
      AssertTrue('the refused edit edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused edit writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointAcceptBothEndKeepingTextAndVersion;
var
  Before: UnicodeString;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      Before := Doc.Text;
      VersionBefore := Doc.Version;
      AssertTrue('the joint accept ends the whole set: ' + Error,
        Catalog.AcceptSessions(Sessions, Error));
      AssertFalse('the driver ends on accept',
        Sessions[0].IsActive);
      AssertFalse('the sibling ends on accept',
        Sessions[1].IsActive);
      AssertTrue('accepting keeps every inserted range',
        Doc.Text = Before);
      AssertTrue('accepting bumps no version',
        Doc.Version = VersionBefore);
      AssertEquals('the joint accept writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointAcceptNilEntryRefusesNamingSession;
var
  Before: UnicodeString;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      Before := Doc.Text;
      VersionBefore := Doc.Version;
      Sessions[1].Free;
      Sessions[1] := nil;
      AssertFalse('a nil entry refuses the joint accept',
        Catalog.AcceptSessions(Sessions, Error));
      AssertTrue('the refusal names the second session: ' + Error,
        Pos('session 2', LowerCase(Error)) > 0);
      AssertTrue('the driver stays active after the refusal',
        Sessions[0].IsActive);
      AssertTrue('the refused accept edits no text',
        Doc.Text = Before);
      AssertTrue('the refused accept bumps no version',
        Doc.Version = VersionBefore);
      AssertEquals('the refused accept writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointAcceptEmptySetRefuses;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertFalse('an empty session set refuses the joint accept',
        Catalog.AcceptSessions(Sessions, Error));
      AssertTrue('the refusal names the missing sessions: ' + Error,
        Pos('at least one session', Error) > 0);
      AssertTrue('the refused accept edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused accept writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointCancelDriverCancelsWhileSiblingEnds;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the default lands at the first caret',
        Pos('WriteLn(x);implementation', string(Doc.Text)) > 0);
      AssertTrue('the default lands at the second caret',
        Pos('WriteLn(x);end.', string(Doc.Text)) > 0);
      AssertFalse('a live sibling cannot follow the driver cancel',
        Catalog.CancelSessions(Sessions, Error));
      AssertTrue('the refusal names the second session: ' + Error,
        Pos('session 2', LowerCase(Error)) > 0);
      AssertTrue('the driver range is removed',
        Pos('WriteLn(x);implementation', string(Doc.Text)) = 0);
      AssertTrue('the ended sibling keeps its range',
        Pos('WriteLn(x);end.', string(Doc.Text)) > 0);
      AssertTrue('the driver removal is a versioned document edit',
        Doc.Version = Sessions[0].BaseVersion);
      AssertFalse('the driver ends on cancel',
        Sessions[0].IsActive);
      AssertFalse('the ended sibling stays ended',
        Sessions[1].IsActive);
      AssertEquals('the refused cancel writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointCancelStaleSetRefusesNamingSession;
var
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    CaretTwo := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    AssertTrue('the fixture names the second caret', CaretTwo > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands sessions at both carets: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      AssertTrue('the unrelated edit lands as document text',
        Sessions[0].EditPlaceholder('yz', Error));
      AssertTrue('the driver session stays version-current',
        Sessions[0].BaseVersion = Doc.Version);
      AssertFalse('the joint cancel refuses on the stale set',
        Catalog.CancelSessions(Sessions, Error));
      AssertTrue('the refusal names the stale sibling: ' + Error,
        Pos('session 2', LowerCase(Error)) > 0);
      AssertTrue('the stale set keeps the driver version',
        Doc.Version = Sessions[0].BaseVersion);
      AssertTrue('the driver edited range is removed',
        Pos('WriteLn(yz);implementation', string(Doc.Text)) = 0);
      AssertTrue('the stale sibling keeps the default',
        Pos('WriteLn(x);end.', string(Doc.Text)) > 0);
      AssertEquals('the refused cancel writes no file',
        Original, ReadTestFile(DocPath));
      for Index := 0 to High(Sessions) do
        Sessions[Index].Free;
      Sessions := nil;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MultiCaretJointCancelEmptySetRefuses;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertFalse('an empty session set refuses the joint cancel',
        Catalog.CancelSessions(Sessions, Error));
      AssertTrue('the refusal names the missing sessions: ' + Error,
        Pos('at least one session', Error) > 0);
      AssertTrue('the refused cancel edits nothing',
        Doc.Version = 0);
      AssertEquals('the refused cancel writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ScaffoldOutputIsAlwaysAPlan;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Preview: TStringList;
  Provider: TTyPascalUnitScaffold;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
begin
  Provider := TTyPascalUnitScaffold.Create('scaffold.unit', '1.0',
    ScaffoldOrigin);
  try
    AssertTrue('the unit name accepts as a typed input',
      Provider.SetInput('UnitName', tikUnitName, 'MyUnit', Error));
    Plan := nil;
    AssertTrue('the scaffold builds: ' + Error,
      Provider.BuildPlan(Plan, Error));
    try
      AssertTrue('scaffold output is always a plan', Plan <> nil);
      AssertTrue('the scaffold plan resolves', Plan.IsResolved);
      AssertEquals('the scaffold plan carries one file', 1,
        Plan.FileCount);
      AssertEquals('the scaffold plan names the unit file',
        'MyUnit.pas', Plan.Files[0].RelPath);
      AssertTrue('the unit name keeps its kind through planning',
        Plan.Parameters[0].InputKind = tikUnitName);
      Preview := Plan.Preview;
      try
        AssertTrue('the plan preview names the unit file',
          Pos('MyUnit.pas', Preview.Text) > 0);
      finally
        Preview.Free;
      end;
      Validator := TTyPlanValidator.Create;
      try
        Validation := Validator.Validate(Plan, TargetDir);
      finally
        Validator.Free;
      end;
      AssertTrue('the scaffold plan validates clean',
        Validation.IsValid);
      AssertFalse('building a plan writes no target files',
        FileExists(IncludeTrailingPathDelimiter(TargetDir) +
        'MyUnit.pas'));
      AssertFalse('building a plan creates no target directory',
        DirectoryExists(TargetDir));
    finally
      Plan.Free;
    end;
  finally
    Provider.Free;
  end;
end;

procedure TSnippetTests.ScaffoldInvalidInputRefusesWithoutWriting;
var
  Error: string;
  Plan: TTyGenerationPlan;
  Provider: TTyPascalUnitScaffold;
begin
  Provider := TTyPascalUnitScaffold.Create('scaffold.unit', '1.0',
    ScaffoldOrigin);
  try
    AssertFalse('a leading digit is not a unit name',
      Provider.SetInput('UnitName', tikUnitName, '1Bad', Error));
    AssertTrue('the refusal names the unit rule',
      Pos('valid Pascal unit name', Error) > 0);
    Plan := nil;
    AssertFalse('building without the unit name refuses',
      Provider.BuildPlan(Plan, Error));
    AssertTrue('the refusal names the missing value',
      Pos('requires a value', Error) > 0);
    AssertTrue('a refused build returns no plan', Plan = nil);
    AssertFalse('a refused build writes no target directory',
      DirectoryExists(TargetDir));
  finally
    Provider.Free;
  end;
end;

procedure TSnippetTests.ChoiceExpansionLandsFirstItemWithList;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Files: TStringList;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'WriteLn(${1|one,two,three|});');
    try
      AssertTrue('the choice expansion applies',
        Session.Expand(Error));
      AssertTrue('the first choice lands as document text',
        Pos('WriteLn(one);', string(Doc.Text)) > 0);
      AssertTrue('no raw choice syntax survives',
        Pos('|', string(Doc.Text)) = 0);
      AssertTrue('the expansion is a versioned document edit',
        Doc.Version = 1);
      AssertEquals('the choice list is exposed in order', 3,
        Session.ChoiceCount(1));
      AssertEquals('the first choice is first', 'one',
        string(Session.ChoiceAt(1, 0)));
      AssertEquals('the second choice is second', 'two',
        string(Session.ChoiceAt(1, 1)));
      AssertEquals('the third choice is third', 'three',
        string(Session.ChoiceAt(1, 2)));
      AssertEquals('the choice forms one tab stop', 1,
        Session.PlaceholderCount);
      AssertEquals('the choice stop is active', 1,
        Session.ActiveNumber);
      Files := CollectFiles(FRoot);
      try
        AssertEquals('a choice expansion writes no files', 1,
          Files.Count);
      finally
        Files.Free;
      end;
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ChoosingPropagatesToMirrorsVersioned;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Files: TStringList;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      '${1|red,green,blue|} := $1;');
    try
      AssertTrue('the linked choice expansion applies',
        Session.Expand(Error));
      AssertTrue('both mirrors expand with the first choice',
        Pos('red := red;', string(Doc.Text)) > 0);
      AssertTrue('choosing the second item applies',
        Session.ChooseChoice(1, 'green', Error));
      AssertTrue('every mirror carries the chosen value',
        Pos('green := green;', string(Doc.Text)) > 0);
      AssertTrue('no stale mirror survives',
        Pos('red', string(Doc.Text)) = 0);
      AssertTrue('the choice edit is a versioned document edit',
        Doc.Version = 2);
      Files := CollectFiles(FRoot);
      try
        AssertEquals('a choice edit writes no files', 1,
          Files.Count);
      finally
        Files.Free;
      end;
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.OffListChoiceRefusesWithoutEditing;
var
  Before: UnicodeString;
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
  VersionBefore: QWord;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'WriteLn(${1|one,two|});');
    try
      AssertTrue('the guarded expansion applies',
        Session.Expand(Error));
      Before := Doc.Text;
      VersionBefore := Doc.Version;
      AssertFalse('an off-list choice refuses',
        Session.ChooseChoice(1, 'three', Error));
      AssertTrue('the refusal names the placeholder',
        Pos('1', Error) > 0);
      AssertTrue('a refused choice edits no text',
        Doc.Text = Before);
      AssertTrue('a refused choice bumps no version',
        Doc.Version = VersionBefore);
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.NavigationReachesChoiceStopAndPlainKeepsZeroChoices;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'for ${1:i} := 0 to ${2|low,high|} do begin $0 end');
    try
      AssertTrue('the mixed expansion applies',
        Session.Expand(Error));
      AssertEquals('three stops parse in order', 3,
        Session.PlaceholderCount);
      AssertEquals('the plain stop carries no choices', 0,
        Session.ChoiceCount(1));
      AssertEquals('the choice stop carries two choices', 2,
        Session.ChoiceCount(2));
      AssertTrue('tab reaches the choice stop',
        Session.Advance(Error));
      AssertEquals('the choice stop is active', 2,
        Session.ActiveNumber);
      AssertTrue('choosing at the reached stop applies',
        Session.ChooseChoice(2, 'high', Error));
      AssertTrue('the chosen value lands as document text',
        Pos('high', string(Doc.Text)) > 0);
    finally
      Session.Free;
    end;
    Session := TTySnippetSession.Create(Doc,
      Length(Doc.Text) + 1, 'for ${1:i} := 0 do;');
    try
      AssertTrue('a plain default expansion applies',
        Session.Expand(Error));
      AssertEquals('a plain default keeps zero choices', 0,
        Session.ChoiceCount(1));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.SurroundWrapsSelectionWithPrefixAndSuffix;
var
  Doc: TTyDocument;
  Error: string;
  Files: TStringList;
  Original: RawByteString;
  SelStart: Integer;
  Session: TTySnippetSession;
begin
  Original := 'program demo;'#10'begin'#10'  Foo;'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    SelStart := Pos('Foo;', string(Doc.Text));
    AssertTrue('the fixture names a selection', SelStart > 0);
    Session := TTySnippetSession.Create(Doc, SelStart,
      'begin $SEL end');
    try
      AssertTrue('the surround expansion applies',
        Session.Surround(SelStart, Length('Foo;'), Error));
      AssertTrue('prefix and suffix wrap the selection',
        Pos('begin Foo; end', string(Doc.Text)) > 0);
      AssertTrue('no raw marker survives',
        Pos('$SEL', string(Doc.Text)) = 0);
      AssertTrue('the surround is a versioned document edit',
        Doc.Version = 1);
      AssertEquals('the surround never writes the file',
        Original, ReadTestFile(DocPath));
      Files := CollectFiles(FRoot);
      try
        AssertEquals('a surround writes no arbitrary files', 1,
          Files.Count);
      finally
        Files.Free;
      end;
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.SurroundKeepsPlaceholdersAndChoicesBesideMarker;
var
  Before: UnicodeString;
  Doc: TTyDocument;
  Error: string;
  SelStart: Integer;
  Session: TTySnippetSession;
  VersionBefore: QWord;
begin
  WriteDoc('begin X end.'#10);
  Doc := LoadDoc;
  try
    SelStart := Pos('X', string(Doc.Text));
    AssertTrue('the fixture names a selection', SelStart > 0);
    Session := TTySnippetSession.Create(Doc, SelStart,
      '${1:Name}($SEL, ${2|a,b|})');
    try
      AssertTrue('the marked surround applies: ' + Error,
        Session.Surround(SelStart, Length('X'), Error));
      AssertTrue('the selection lands inside the expansion',
        Pos('Name(X, a)', string(Doc.Text)) > 0);
      AssertTrue('no raw marker survives',
        Pos('$SEL', string(Doc.Text)) = 0);
      AssertTrue('no raw choice syntax survives',
        Pos('|', string(Doc.Text)) = 0);
      AssertTrue('the marked surround is a versioned edit',
        Doc.Version = 1);
      AssertEquals('two stops parse beside the marker', 2,
        Session.PlaceholderCount);
      AssertEquals('the first stop is active', 1,
        Session.ActiveNumber);
      AssertEquals('the plain stop carries no choices', 0,
        Session.ChoiceCount(1));
      AssertEquals('the choice stop carries two choices', 2,
        Session.ChoiceCount(2));
      Before := Doc.Text;
      VersionBefore := Doc.Version;
      AssertTrue('tab reaches the choice stop',
        Session.Advance(Error));
      AssertEquals('the choice stop is active', 2,
        Session.ActiveNumber);
      AssertTrue('navigation edits no text', Doc.Text = Before);
      AssertTrue('navigation bumps no version',
        Doc.Version = VersionBefore);
      AssertTrue('choosing at the reached stop applies',
        Session.ChooseChoice(2, 'b', Error));
      AssertTrue('the chosen value lands as document text',
        Pos('Name(X, b)', string(Doc.Text)) > 0);
      AssertTrue('the choice edit is a versioned document edit',
        Doc.Version = 2);
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.EmptySelectionRefusesWithoutEditing;
var
  Before: UnicodeString;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  SelStart: Integer;
  Session: TTySnippetSession;
begin
  Original := 'program demo;'#10'begin'#10'  Foo;'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Before := Doc.Text;
    SelStart := Pos('Foo;', string(Doc.Text));
    Session := TTySnippetSession.Create(Doc, SelStart,
      'begin $SEL end');
    try
      AssertFalse('an empty selection refuses',
        Session.Surround(SelStart, 0, Error));
      AssertTrue('the refusal names the selection',
        Pos('selection', LowerCase(Error)) > 0);
    finally
      Session.Free;
    end;
    AssertTrue('a refused surround edits no text',
      Doc.Text = Before);
    AssertTrue('a refused surround bumps no version',
      Doc.Version = 0);
    AssertEquals('a refused surround writes no file',
      Original, ReadTestFile(DocPath));
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.OutOfRangeSelectionRefusesWithoutEditing;
var
  Before: UnicodeString;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin X end.'#10);
  Doc := LoadDoc;
  try
    Before := Doc.Text;
    Session := TTySnippetSession.Create(Doc, 1, 'begin $SEL end');
    try
      AssertFalse('a selection before the document refuses',
        Session.Surround(0, 1, Error));
      AssertTrue('the refusal names the range',
        Pos('outside the document', Error) > 0);
    finally
      Session.Free;
    end;
    Session := TTySnippetSession.Create(Doc, 1, 'begin $SEL end');
    try
      AssertFalse('a selection past the document refuses',
        Session.Surround(Length(Doc.Text) + 1, 1, Error));
      AssertTrue('the past-end refusal names the range',
        Pos('outside the document', Error) > 0);
    finally
      Session.Free;
    end;
    AssertTrue('a refused surround edits no text',
      Doc.Text = Before);
    AssertTrue('a refused surround bumps no version',
      Doc.Version = 0);
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.MarkerFreeBodyStillExpandsAtCaret;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret, 'begin end');
    try
      AssertTrue('the marker-free expansion applies',
        Session.Expand(Error));
      AssertTrue('the marker-free text lands as document text',
        Pos('begin end', string(Doc.Text)) > 0);
      AssertTrue('the marker-free expansion is versioned',
        Doc.Version = 1);
      AssertFalse('a body without tab stops leaves no session',
        Session.IsActive);
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.SurroundWithoutMarkerRefusesNamingIt;
var
  Before: UnicodeString;
  Doc: TTyDocument;
  Error: string;
  SelStart: Integer;
  Session: TTySnippetSession;
begin
  WriteDoc('begin X end.'#10);
  Doc := LoadDoc;
  try
    Before := Doc.Text;
    SelStart := Pos('X', string(Doc.Text));
    Session := TTySnippetSession.Create(Doc, SelStart, 'begin end');
    try
      AssertFalse('a marker-free surround refuses',
        Session.Surround(SelStart, Length('X'), Error));
      AssertTrue('the refusal names the marker',
        Pos('$SEL', Error) > 0);
    finally
      Session.Free;
    end;
    AssertTrue('a refused surround edits no text',
      Doc.Text = Before);
    AssertTrue('a refused surround bumps no version',
      Doc.Version = 0);
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ContextNamesTheInterfaceSection;
var
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
begin
  WriteDoc('unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('uses Classes;', string(Doc.Text));
    AssertTrue('the fixture names a caret', Caret > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertTrue('the caret reports the interface context',
        Catalog.ContextAt(Doc, Caret) = sicUnitInterface);
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ContextNamesTheImplementationSection;
var
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
begin
  WriteDoc('unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'begin'#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin', string(Doc.Text));
    AssertTrue('the fixture names a caret', Caret > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertTrue('the caret reports the implementation context',
        Catalog.ContextAt(Doc, Caret) = sicUnitImplementation);
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ContextNamesTheProgramMain;
var
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
begin
  WriteDoc('program demo;'#10'begin'#10'  WriteLn;'#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('WriteLn;', string(Doc.Text));
    AssertTrue('the fixture names a caret', Caret > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertTrue('the caret reports the program context',
        Catalog.ContextAt(Doc, Caret) = sicProgramMain);
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.CatalogListsOnlyApplicableSnippets;
var
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Listed: TStringList;
begin
  WriteDoc('unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      Catalog.Register('uses-snippet', [sicUnitInterface]);
      Catalog.Register('impl-snippet', [sicUnitImplementation]);
      Caret := Pos('uses Classes;', string(Doc.Text));
      Listed := Catalog.ApplicableAt(Doc, Caret);
      try
        AssertEquals('the interface caret lists one snippet', 1,
          Listed.Count);
        AssertEquals('the interface caret lists the uses snippet',
          'uses-snippet', Listed[0]);
      finally
        Listed.Free;
      end;
      Caret := Pos('implementation', string(Doc.Text));
      Listed := Catalog.ApplicableAt(Doc, Caret);
      try
        AssertEquals('the implementation caret lists one snippet',
          1, Listed.Count);
        AssertEquals(
          'the implementation caret lists the impl snippet',
          'impl-snippet', Listed[0]);
      finally
        Listed.Free;
      end;
      Listed := Catalog.ApplicableAt(Doc, 0);
      try
        AssertEquals('an empty filter lists every snippet', 2,
          Listed.Count);
      finally
        Listed.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.DynamicUnitNameExpandsSanitized;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  HyphenPath: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'program demo;'#10'begin'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Length(Doc.Text) + 1;
    Session := TTySnippetSession.Create(Doc, Caret, 'unit $UnitName;');
    try
      AssertTrue('the unit-name expansion applies', Session.Expand(Error));
      AssertTrue('the file stem lands as document text',
        Pos('unit demo;', string(Doc.Text)) > 0);
      AssertTrue('no raw unit-name token survives',
        Pos('$UnitName', string(Doc.Text)) = 0);
      AssertTrue('the registry substitution is a versioned edit',
        Doc.Version = 1);
      AssertEquals('the expansion never writes the file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
  HyphenPath := IncludeTrailingPathDelimiter(FRoot) + 'my-unit.pas';
  WriteTestFile(HyphenPath, 'begin '#10'end.'#10);
  Original := ReadTestFile(HyphenPath);
  Doc := TTyDocument.Load(HyphenPath);
  try
    Caret := Length(Doc.Text) + 1;
    Session := TTySnippetSession.Create(Doc, Caret, 'unit $UnitName;');
    try
      AssertTrue('the hyphenated expansion applies', Session.Expand(Error));
      AssertTrue('the hyphen drops to a pascal identifier',
        Pos('unit myunit;', string(Doc.Text)) > 0);
      AssertTrue('no raw unit-name token survives the sanitize',
        Pos('$UnitName', string(Doc.Text)) = 0);
      AssertTrue('the sanitized substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the sanitized expansion writes no file',
        Original, ReadTestFile(HyphenPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.DynamicFileNameExpandsBare;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'program demo;'#10'begin'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Length(Doc.Text) + 1;
    Session := TTySnippetSession.Create(Doc, Caret, 'file is $FileName.');
    try
      AssertTrue('the file-name expansion applies', Session.Expand(Error));
      AssertTrue('the bare file name lands as document text',
        Pos('file is demo.pas.', string(Doc.Text)) > 0);
      AssertTrue('no raw file-name token survives',
        Pos('$FileName', string(Doc.Text)) = 0);
      AssertTrue('the file-name substitution is a versioned edit',
        Doc.Version = 1);
      AssertEquals('the file-name expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UnknownDynamicNameStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'program demo;'#10'begin'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Length(Doc.Text) + 1;
    Session := TTySnippetSession.Create(Doc, Caret, 'call $ProcedureName();');
    try
      AssertTrue('the unknown-name expansion applies', Session.Expand(Error));
      AssertTrue('the unknown name stays literal',
        Pos('$ProcedureName', string(Doc.Text)) > 0);
      AssertTrue('the unknown name keeps one version bump',
        Doc.Version = 1);
      AssertFalse('a literal body leaves no session', Session.IsActive);
      AssertEquals('the literal expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ProcedureNameInsideMethodExpandsToMethodName;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'unit demo;'#10'interface'#10'implementation'#10 +
    'procedure DoThing;'#10'begin'#10'  Log;'#10'end;'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('Log;', string(Doc.Text));
    AssertTrue('the fixture names a caret', Caret > 0);
    Session := TTySnippetSession.Create(Doc, Caret,
      'log $ProcedureName();');
    try
      AssertTrue('the procedure-name expansion applies',
        Session.Expand(Error));
      AssertTrue('the enclosing method lands as document text',
        Pos('log DoThing;', string(Doc.Text)) > 0);
      AssertTrue('no raw procedure-name token survives',
        Pos('$ProcedureName', string(Doc.Text)) = 0);
      AssertTrue('the procedure-name substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ProcedureNameLandsNearestNameWithParamsStripped;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'unit demo;'#10'interface'#10'implementation'#10 +
    'function First(A: Integer): Integer;'#10'begin'#10 +
    '  Result := A;'#10'end;'#10 +
    'function Second(B: string): string;'#10'begin'#10 +
    '  Result := B;'#10'end;'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('Result := B;', string(Doc.Text));
    AssertTrue('the fixture names a caret', Caret > 0);
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $ProcedureName();');
    try
      AssertTrue('the nearest-name expansion applies',
        Session.Expand(Error));
      AssertTrue('the nearest method lands as document text',
        Pos('name is Second;', string(Doc.Text)) > 0);
      AssertTrue('no raw procedure-name token survives the nearest',
        Pos('$ProcedureName', string(Doc.Text)) = 0);
      AssertTrue('the inserted text carries the bare name only',
        string(Copy(Doc.Text, Caret,
        Length('name is Second;'))) = 'name is Second;');
      AssertTrue('the nearest-name substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the nearest expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.BareProcedureNameExpandsWithoutParens;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'unit demo;'#10'interface'#10'implementation'#10 +
    'procedure DoThing;'#10'begin'#10'  Log;'#10'end;'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('Log;', string(Doc.Text));
    AssertTrue('the fixture names a caret', Caret > 0);
    Session := TTySnippetSession.Create(Doc, Caret,
      'log $ProcedureName;');
    try
      AssertTrue('the bare procedure-name expansion applies',
        Session.Expand(Error));
      AssertTrue('the bare method lands as document text',
        Pos('log DoThing;', string(Doc.Text)) > 0);
      AssertTrue('no bare procedure-name token survives',
        Pos('$ProcedureName', string(Doc.Text)) = 0);
      AssertTrue('the bare substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the bare expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.AddSemicolonAppendsWhenMissing;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'end$AddSemicolon()');
    try
      AssertTrue('the semicolon expansion applies',
        Session.Expand(Error));
      AssertTrue('the semicolon lands as document text',
        Pos('end;', string(Doc.Text)) > 0);
      AssertTrue('no raw semicolon token survives',
        Pos('$AddSemicolon', string(Doc.Text)) = 0);
      AssertTrue('the semicolon substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the semicolon expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.AddSemicolonSkipsWhenPresent;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin ;end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'end$AddSemicolon()');
    try
      AssertTrue('the guarded semicolon expansion applies',
        Session.Expand(Error));
      AssertTrue('no raw semicolon token survives the guard',
        Pos('$AddSemicolon', string(Doc.Text)) = 0);
      AssertTrue('the guard never duplicates the semicolon',
        Pos(';;', string(Doc.Text)) = 0);
      AssertTrue('the guarded substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the guarded expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.BareAddSemicolonExpands;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'end$AddSemicolon');
    try
      AssertTrue('the bare semicolon expansion applies',
        Session.Expand(Error));
      AssertTrue('the bare semicolon lands as document text',
        Pos('end;', string(Doc.Text)) > 0);
      AssertTrue('no bare semicolon token survives',
        Pos('$AddSemicolon', string(Doc.Text)) = 0);
      AssertTrue('the bare substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the bare expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UpperMapsParameterToCasedText;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $Upper(hello)');
    try
      AssertTrue('the upper expansion applies',
        Session.Expand(Error));
      AssertTrue('the upper parameter lands cased',
        Pos('name is HELLO', string(Doc.Text)) > 0);
      AssertTrue('no raw upper token survives',
        Pos('$Upper', string(Doc.Text)) = 0);
      AssertTrue('the upper substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the upper expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.LowerMapsParameterToCasedText;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $Lower(HeLLo)');
    try
      AssertTrue('the lower expansion applies',
        Session.Expand(Error));
      AssertTrue('the lower parameter lands cased',
        Pos('name is hello', string(Doc.Text)) > 0);
      AssertTrue('no raw lower token survives',
        Pos('$Lower', string(Doc.Text)) = 0);
      AssertTrue('the lower substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the lower expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.BareUpperStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $Upper');
    try
      AssertTrue('the bare upper expansion applies',
        Session.Expand(Error));
      AssertTrue('the bare upper name stays literal',
        Pos('$Upper', string(Doc.Text)) > 0);
      AssertTrue('the bare upper substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the bare upper expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UnclosedLowerStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $Lower(abc');
    try
      AssertTrue('the unclosed lower expansion applies',
        Session.Expand(Error));
      AssertTrue('the unclosed lower marker stays literal',
        Pos('$Lower(abc', string(Doc.Text)) > 0);
      AssertTrue('the unclosed lower substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the unclosed lower expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UniqueNameFreeBaseLandsUnchanged;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'var $UniqueName(Item): Integer;');
    try
      AssertTrue('the unique-name expansion applies',
        Session.Expand(Error));
      AssertTrue('the free base lands unchanged',
        Pos('var Item: Integer;', string(Doc.Text)) > 0);
      AssertTrue('no raw unique-name token survives',
        Pos('$UniqueName', string(Doc.Text)) = 0);
      AssertTrue('the unique-name substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the unique-name expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UniqueNameTakenBaseGainsNumericSuffix;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'var Item: Integer;'#10'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'var $UniqueName(Item): Integer;');
    try
      AssertTrue('the colliding unique-name expansion applies',
        Session.Expand(Error));
      AssertTrue('the taken base gains the smallest absent suffix',
        Pos('var Item1: Integer;', string(Doc.Text)) > 0);
      AssertTrue('no raw unique-name token survives the collision',
        Pos('$UniqueName', string(Doc.Text)) = 0);
      AssertTrue('the colliding substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the colliding expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.BareUniqueNameStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $UniqueName');
    try
      AssertTrue('the bare unique-name expansion applies',
        Session.Expand(Error));
      AssertTrue('the bare unique-name stays literal',
        Pos('$UniqueName', string(Doc.Text)) > 0);
      AssertTrue('the bare unique-name substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the bare unique-name expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UnclosedUniqueNameStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $UniqueName(abc');
    try
      AssertTrue('the unclosed unique-name expansion applies',
        Session.Expand(Error));
      AssertTrue('the unclosed unique-name marker stays literal',
        Pos('$UniqueName(abc', string(Doc.Text)) > 0);
      AssertTrue('the unclosed unique-name substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the unclosed unique-name expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.WordAtCursorInsideWordLandsThatWord;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'var Counter: Integer;'#10'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('Counter', string(Doc.Text)) + 2;
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $WordAtCursor;');
    try
      AssertTrue('the word-at-cursor expansion applies',
        Session.Expand(Error));
      AssertTrue('the word at the caret lands',
        Pos('name is Counter;', string(Doc.Text)) > 0);
      AssertTrue('no raw word-at-cursor token survives',
        Pos('$WordAtCursor', string(Doc.Text)) = 0);
      AssertTrue('the word-at-cursor substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the word-at-cursor expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.WordAtCursorOnWhitespaceLandsEmpty;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is [$WordAtCursor]end');
    try
      AssertTrue('the whitespace word-at-cursor expansion applies',
        Session.Expand(Error));
      AssertTrue('whitespace lands an empty word',
        Pos('name is []end', string(Doc.Text)) > 0);
      AssertTrue('no raw token survives the empty word',
        Pos('$WordAtCursor', string(Doc.Text)) = 0);
      AssertTrue('the empty-word substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the empty-word expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.WordAtCursorParenFormResolves;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'var Counter: Integer;'#10'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('Counter', string(Doc.Text)) + 2;
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $WordAtCursor();');
    try
      AssertTrue('the paren word-at-cursor expansion applies',
        Session.Expand(Error));
      AssertTrue('the paren form lands the word',
        Pos('name is Counter;', string(Doc.Text)) > 0);
      AssertTrue('no raw paren token survives',
        Pos('$WordAtCursor', string(Doc.Text)) = 0);
      AssertTrue('the paren substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the paren expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UnclosedWordAtCursorStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $WordAtCursor(abc');
    try
      AssertTrue('the unclosed word-at-cursor expansion applies',
        Session.Expand(Error));
      AssertTrue('the unclosed word-at-cursor marker stays literal',
        Pos('$WordAtCursor(abc', string(Doc.Text)) > 0);
      AssertTrue('the unclosed substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the unclosed expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.AddMissingEndInsertsWhenMissing;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'program demo;'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Length(Doc.Text) + 1;
    Session := TTySnippetSession.Create(Doc, Caret,
      'begin $AddMissingEnd()');
    try
      AssertTrue('the missing-end expansion applies',
        Session.Expand(Error));
      AssertTrue('the missing block end is inserted',
        Pos('end;', string(Doc.Text)) > 0);
      AssertTrue('no raw missing-end token survives',
        Pos('$AddMissingEnd', string(Doc.Text)) = 0);
      AssertTrue('the missing-end substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the missing-end expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.AddMissingEndSuppressesWhenPresent;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := 1;
    Session := TTySnippetSession.Create(Doc, Caret,
      'begin $AddMissingEnd()');
    try
      AssertTrue('the present-end expansion applies',
        Session.Expand(Error));
      AssertTrue('the present block end is not duplicated',
        Pos('end;', string(Doc.Text)) = 0);
      AssertTrue('no raw token survives the suppression',
        Pos('$AddMissingEnd', string(Doc.Text)) = 0);
      AssertTrue('the suppression is a versioned edit',
        Doc.Version = 1);
      AssertEquals('the suppression writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.BareAddMissingEndInserts;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'program demo;'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Length(Doc.Text) + 1;
    Session := TTySnippetSession.Create(Doc, Caret,
      'begin $AddMissingEnd');
    try
      AssertTrue('the bare missing-end expansion applies',
        Session.Expand(Error));
      AssertTrue('the bare form inserts the missing end',
        Pos('end;', string(Doc.Text)) > 0);
      AssertTrue('no raw bare token survives',
        Pos('$AddMissingEnd', string(Doc.Text)) = 0);
      AssertTrue('the bare substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the bare expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UnclosedAddMissingEndStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'x $AddMissingEnd(abc');
    try
      AssertTrue('the unclosed missing-end expansion applies',
        Session.Expand(Error));
      AssertTrue('the unclosed missing-end marker stays literal',
        Pos('$AddMissingEnd(abc', string(Doc.Text)) > 0);
      AssertTrue('the unclosed substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the unclosed expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.SurroundComposesRegistryWithSelection;
var
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  SelStart: Integer;
  Session: TTySnippetSession;
begin
  Original := 'program demo;'#10'begin'#10'  Foo;'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    SelStart := Pos('Foo;', string(Doc.Text));
    AssertTrue('the fixture names a selection', SelStart > 0);
    Session := TTySnippetSession.Create(Doc, SelStart,
      'unit $UnitName; begin $SEL end');
    try
      AssertTrue('the registry surround applies',
        Session.Surround(SelStart, Length('Foo;'), Error));
      AssertTrue('the registry and selection compose',
        Pos('unit demo; begin Foo; end', string(Doc.Text)) > 0);
      AssertTrue('no raw unit-name token survives the surround',
        Pos('$UnitName', string(Doc.Text)) = 0);
      AssertTrue('no raw marker survives the surround',
        Pos('$SEL', string(Doc.Text)) = 0);
      AssertTrue('the composed surround is a versioned edit',
        Doc.Version = 1);
      AssertEquals('the composed surround writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

function DciSampleText: UnicodeString;
begin
  Result := '[be | begin end else begin end]'#13#10 +
    '$(AttributesStart)'#13#10 +
    'EnableMakros=true'#13#10 +
    '$(AttributesEnd)'#13#10 +
    'begin'#13#10 +
    '  |'#13#10 +
    'end$AddSemicolon()'#13#10 +
    '[ifs | if (no begin/end)]'#13#10 +
    '$(AttributesStart)'#13#10 +
    'EnableMakros=true'#13#10 +
    '$(AttributesEnd)'#13#10 +
    'if $Param(Conditional) then'#13#10 +
    '  |'#13#10;
end;

procedure TSnippetTests.DciImportListsBothTriggers;
var
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Listed: TStringList;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the two-template import returns two', 2,
        Catalog.ImportDci(DciSampleText));
      Listed := Catalog.ApplicableAt(Doc, 0);
      try
        AssertTrue('the empty filter lists the be trigger',
          Listed.IndexOf('be') >= 0);
        AssertTrue('the empty filter lists the ifs trigger',
          Listed.IndexOf('ifs') >= 0);
      finally
        Listed.Free;
      end;
      AssertEquals('the be description names the template',
        'begin end else begin end',
        Catalog.DescriptionOf('be'));
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.DciImportStripsAttributesKeepsCaret;
var
  Body: UnicodeString;
  Catalog: TTySnippetCatalog;
begin
  Catalog := TTySnippetCatalog.Create;
  try
    AssertEquals('the import returns two', 2,
      Catalog.ImportDci(DciSampleText));
    Body := Catalog.BodyOf('be');
    AssertTrue('the stored body keeps the begin line',
      Pos('begin', string(Body)) > 0);
    AssertTrue('the stored body keeps the caret marker',
      Pos('|', string(Body)) > 0);
    AssertTrue('the stored body carries no attribute block',
      Pos('$(Attributes', string(Body)) = 0);
    AssertTrue('the macro text stays literal for a later slice',
      Pos('$Param(Conditional)',
      string(Catalog.BodyOf('ifs'))) > 0);
  finally
    Catalog.Free;
  end;
end;

procedure TSnippetTests.DciMalformedHeaderIgnored;
var
  Catalog: TTySnippetCatalog;
begin
  Catalog := TTySnippetCatalog.Create;
  try
    AssertEquals('one valid template beside a broken line returns one',
      1, Catalog.ImportDci('[broken'#10 +
      '[ok | fine]'#10 + 'body|'#10 +
      '[ok | second]'#10 + 'other|'#10));
    AssertEquals('the duplicate trigger keeps its first body',
      'body|'#10, string(Catalog.BodyOf('ok')));
    AssertEquals('the unknown body stays empty', '',
      string(Catalog.BodyOf('missing')));
  finally
    Catalog.Free;
  end;
end;

procedure TSnippetTests.DciEmptyReturnsZero;
var
  Catalog: TTySnippetCatalog;
begin
  Catalog := TTySnippetCatalog.Create;
  try
    AssertEquals('empty text imports nothing', 0,
      Catalog.ImportDci(''));
    AssertEquals('the unknown body stays empty', '',
      string(Catalog.BodyOf('missing')));
  finally
    Catalog.Free;
  end;
end;

procedure TSnippetTests.ImportedParamsExpandAsNumberedDefaults;
var
  Catalog: TTySnippetCatalog;
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the two-param import returns one', 1,
        Catalog.ImportDci('[pp | two params]'#10 +
        'call $Param(First) with $Param(Second)'#10));
      Session := nil;
      AssertTrue('the imported expansion applies: ' + Error,
        Catalog.ExpandImported(Doc, Caret, 'pp', Session, Error));
      try
        AssertTrue('both defaults land as document text',
          Pos('call First with Second', string(Doc.Text)) > 0);
        AssertTrue('no raw param macro survives',
          Pos('$Param', string(Doc.Text)) = 0);
        AssertTrue('the imported expansion is a versioned edit',
          Doc.Version = 1);
        AssertEquals('two params parse as two tab stops', 2,
          Session.PlaceholderCount);
        AssertEquals('the first stop is active', 1,
          Session.ActiveNumber);
      finally
        Session.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ImportedCaretLandsFinalStop;
var
  AfterExpand: UnicodeString;
  Catalog: TTySnippetCatalog;
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
  VersionAfter: QWord;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the caret import returns one', 1,
        Catalog.ImportDci('[pc | param plus caret]'#10 +
        'if $Param(Value) then$AddSemicolon()'#10 +
        '  |'#10));
      Session := nil;
      AssertTrue('the caret import expansion applies: ' + Error,
        Catalog.ExpandImported(Doc, Caret, 'pc', Session, Error));
      try
        AssertTrue('the param default lands as document text',
          Pos('if Value then;', string(Doc.Text)) > 0);
        AssertTrue('the semicolon macro resolves',
          Pos('$AddSemicolon', string(Doc.Text)) = 0);
        AssertTrue('no raw caret marker survives',
          Pos('|', string(Doc.Text)) = 0);
        AssertTrue('the caret expansion is a versioned edit',
          Doc.Version = 1);
        AssertEquals('the param and the caret parse as two stops', 2,
          Session.PlaceholderCount);
        AssertEquals('the param stop is active first', 1,
          Session.ActiveNumber);
        AfterExpand := Doc.Text;
        VersionAfter := Doc.Version;
        AssertTrue('tab reaches the imported caret stop',
          Session.Advance(Error));
        AssertEquals('the imported caret is the final stop', 0,
          Session.ActiveNumber);
        AssertTrue('navigation edits no text',
          Doc.Text = AfterExpand);
        AssertTrue('navigation bumps no version',
          Doc.Version = VersionAfter);
      finally
        Session.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UnknownImportedTriggerRefusesWithoutEditing;
var
  Before: UnicodeString;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Before := Doc.Text;
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the sample import returns two', 2,
        Catalog.ImportDci(DciSampleText));
      Session := nil;
      AssertFalse('an unknown imported trigger refuses',
        Catalog.ExpandImported(Doc, 1, 'missing', Session, Error));
      AssertTrue('the refusal names the trigger',
        Pos('missing', Error) > 0);
      AssertTrue('a refused import returns no session',
        Session = nil);
      AssertTrue('a refused import edits no text',
        Doc.Text = Before);
      AssertTrue('a refused import bumps no version',
        Doc.Version = 0);
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UnclosedParamMarkerStaysLiteral;
var
  Catalog: TTySnippetCatalog;
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the unclosed import returns one', 1,
        Catalog.ImportDci('[uc | unclosed]'#10 +
        'call $Param(Value then'#10));
      Session := nil;
      AssertTrue('the unclosed expansion still applies',
        Catalog.ExpandImported(Doc, Caret, 'uc', Session, Error));
      try
        AssertTrue('the unclosed marker stays literal',
          Pos('$Param(Value then', string(Doc.Text)) > 0);
        AssertTrue('the literal expansion is a versioned edit',
          Doc.Version = 1);
      finally
        Session.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ImportedSyncNumericMirrorsFirstValue;
var
  Catalog: TTySnippetCatalog;
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the sync numeric import returns one', 1,
        Catalog.ImportDci('[sn | sync numeric]'#10 +
        'call $Param(Name) then $Param(Name,sync=1)'#10));
      Session := nil;
      AssertTrue('the sync numeric expansion applies: ' + Error,
        Catalog.ExpandImported(Doc, Caret, 'sn', Session, Error));
      try
        AssertTrue('both mirrors land the first value',
          Pos('call Name then Name', string(Doc.Text)) > 0);
        AssertTrue('no raw param macro survives the sync',
          Pos('$Param', string(Doc.Text)) = 0);
        AssertTrue('the sync expansion is a versioned edit',
          Doc.Version = 1);
        AssertEquals('the sync pair parses as one tab stop', 1,
          Session.PlaceholderCount);
        AssertEquals('the mirrored stop is active', 1,
          Session.ActiveNumber);
      finally
        Session.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ImportedSyncBareMirrorsByValue;
var
  Catalog: TTySnippetCatalog;
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the bare sync import returns one', 1,
        Catalog.ImportDci('[sb | bare sync]'#10 +
        'call $Param(Item) with $Param(Item,Sync)'#10));
      Session := nil;
      AssertTrue('the bare sync expansion applies: ' + Error,
        Catalog.ExpandImported(Doc, Caret, 'sb', Session, Error));
      try
        AssertTrue('the bare pair lands the shared value',
          Pos('call Item with Item', string(Doc.Text)) > 0);
        AssertTrue('no raw param macro survives the bare sync',
          Pos('$Param', string(Doc.Text)) = 0);
        AssertTrue('the bare sync expansion is versioned',
          Doc.Version = 1);
        AssertEquals('the bare pair parses as one tab stop', 1,
          Session.PlaceholderCount);
        AssertEquals('the bare stop is active', 1,
          Session.ActiveNumber);
      finally
        Session.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ImportedSyncDefaultStripsToBase;
var
  Catalog: TTySnippetCatalog;
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the default import returns one', 1,
        Catalog.ImportDci('[sd | default strip]'#10 +
        'do $Param(FreeStatement,default) end'#10));
      Session := nil;
      AssertTrue('the default expansion applies: ' + Error,
        Catalog.ExpandImported(Doc, Caret, 'sd', Session, Error));
      try
        AssertTrue('the base lands without the option',
          Pos('do FreeStatement end', string(Doc.Text)) > 0);
        AssertTrue('no raw default option survives',
          Pos(',default', string(Doc.Text)) = 0);
        AssertTrue('no raw param macro survives the default',
          Pos('$Param', string(Doc.Text)) = 0);
        AssertTrue('the default expansion is a versioned edit',
          Doc.Version = 1);
        AssertEquals('the stripped base parses as one stop', 1,
          Session.PlaceholderCount);
      finally
        Session.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UnclosedSyncParamStaysLiteral;
var
  Catalog: TTySnippetCatalog;
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('begin '#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the unclosed sync import returns one', 1,
        Catalog.ImportDci('[us | unclosed sync]'#10 +
        'call $Param(Name,sync=1 then'#10));
      Session := nil;
      AssertTrue('the unclosed sync expansion still applies',
        Catalog.ExpandImported(Doc, Caret, 'us', Session, Error));
      try
        AssertTrue('the unclosed sync marker stays literal',
          Pos('$Param(Name,sync=1 then', string(Doc.Text)) > 0);
        AssertTrue('the unclosed sync expansion is versioned',
          Doc.Version = 1);
      finally
        Session.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.PrevWordIndexedLandsRotatedWords;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'i 0 count-1 forb'#10'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('forb', string(Doc.Text)) + Length('forb');
    Session := TTySnippetSession.Create(Doc, Caret,
      'for $PrevWord(1) := $PrevWord(2) to $PrevWord(3) do');
    try
      AssertTrue('the prev-word expansion applies',
        Session.Expand(Error));
      AssertTrue('the rotated leading words land',
        Pos('for i := 0 to count-1 do', string(Doc.Text)) > 0);
      AssertTrue('no raw prev-word token survives',
        Pos('$PrevWord', string(Doc.Text)) = 0);
      AssertTrue('the prev-word substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the prev-word expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.PrevWordZeroLandsTriggerWord;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'i 0 count-1 forb'#10'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('forb', string(Doc.Text)) + Length('forb');
    Session := TTySnippetSession.Create(Doc, Caret,
      'template:$PrevWord(0)');
    try
      AssertTrue('the trigger-word expansion applies',
        Session.Expand(Error));
      AssertTrue('the trigger word lands',
        Pos('template:forb', string(Doc.Text)) > 0);
      AssertTrue('no raw trigger token survives',
        Pos('$PrevWord', string(Doc.Text)) = 0);
      AssertTrue('the trigger substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the trigger expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.BarePrevWordStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $PrevWord end');
    try
      AssertTrue('the bare prev-word expansion applies',
        Session.Expand(Error));
      AssertTrue('the bare prev-word marker stays literal',
        Pos('$PrevWord end', string(Doc.Text)) > 0);
      AssertTrue('the bare substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the bare expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.UnclosedPrevWordStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'name is $PrevWord(1 end');
    try
      AssertTrue('the unclosed prev-word expansion applies',
        Session.Expand(Error));
      AssertTrue('the unclosed prev-word marker stays literal',
        Pos('$PrevWord(1 end', string(Doc.Text)) > 0);
      AssertTrue('the unclosed substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the unclosed expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ClockDateFormattedLandsShapedDate;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Inserted: UnicodeString;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'stamp is $Date(yyyy-mm-dd) end');
    try
      AssertTrue('the clock date expansion applies',
        Session.Expand(Error));
      AssertTrue('no raw date token survives',
        Pos('$Date', string(Doc.Text)) = 0);
      Inserted := Copy(Doc.Text, Session.InsertedStart,
        Session.InsertedLength);
      AssertTrue('the formatted date lands shaped',
        (Length(Inserted) = Length('stamp is  end') + 10) and
        (Pos('-', string(Inserted)) > 0));
      AssertTrue('the formatted date carries two dashes',
        (Length(string(Inserted)) -
        Length(StringReplace(string(Inserted), '-',
        '', [rfReplaceAll])) = 2));
      AssertTrue('the clock substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the clock expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ClockTimeBareLandsNonEmpty;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'stamp is $Time end');
    try
      AssertTrue('the clock time expansion applies',
        Session.Expand(Error));
      AssertTrue('no raw time token survives',
        Pos('$Time', string(Doc.Text)) = 0);
      AssertTrue('the bare time lands non-empty',
        Session.InsertedLength > Length('stamp is  end'));
      AssertTrue('the clock substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the clock expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ClockDateTimeFormattedLandsShapedStamp;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'stamp is $DateTime(yyyy-mm-dd hh:nn) end');
    try
      AssertTrue('the clock datetime expansion applies',
        Session.Expand(Error));
      AssertTrue('no raw datetime token survives',
        Pos('$DateTime', string(Doc.Text)) = 0);
      AssertTrue('the formatted stamp carries dashes',
        (Pos('-', string(Doc.Text)) > 0));
      AssertTrue('the formatted stamp is longer than a date',
        Session.InsertedLength > Length('stamp is  end') + 10);
      AssertTrue('the clock substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the clock expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.ClockUnclosedDateStaysLiteral;
var
  Caret: Integer;
  Doc: TTyDocument;
  Error: string;
  Original: RawByteString;
  Session: TTySnippetSession;
begin
  Original := 'begin '#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('begin ', string(Doc.Text)) + Length('begin ');
    Session := TTySnippetSession.Create(Doc, Caret,
      'stamp is $Date(yyyy-mm-dd end');
    try
      AssertTrue('the unclosed clock expansion applies',
        Session.Expand(Error));
      AssertTrue('the unclosed clock marker stays literal',
        Pos('$Date(yyyy-mm-dd end', string(Doc.Text)) > 0);
      AssertTrue('the unclosed substitution is versioned',
        Doc.Version = 1);
      AssertEquals('the unclosed expansion writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Session.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.DefaultSeedNilRefuses;
begin
  AssertEquals('nil catalog seeds nothing', 0, SeedDefaultSnippets(nil));
end;

procedure TSnippetTests.DefaultSeedLandsThreeTriggers;
var
  Catalog: TTySnippetCatalog;
begin
  Catalog := TTySnippetCatalog.Create;
  try
    AssertEquals('fresh catalog seeds them all', 14, SeedDefaultSnippets(Catalog));
    AssertTrue('the for trigger is known', Catalog.HasTrigger('for'));
    AssertTrue('the if trigger is known', Catalog.HasTrigger('if'));
    AssertTrue('the proc trigger is known', Catalog.HasTrigger('proc'));
    AssertTrue('the for body is present', Catalog.BodyOf('for') <> '');
    AssertTrue('the if body is present', Catalog.BodyOf('if') <> '');
    AssertTrue('the proc body is present', Catalog.BodyOf('proc') <> '');
  finally
    Catalog.Free;
  end;
end;

procedure TSnippetTests.DefaultSeedSecondRunKeepsCount;
var
  Catalog: TTySnippetCatalog;
  First: Integer;
begin
  Catalog := TTySnippetCatalog.Create;
  try
    First := SeedDefaultSnippets(Catalog);
    AssertEquals('first seed lands them', 14, First);
    AssertEquals('second seed imports nothing', 0, SeedDefaultSnippets(Catalog));
    AssertTrue('the for trigger survives', Catalog.HasTrigger('for'));
    AssertTrue('the if trigger survives', Catalog.HasTrigger('if'));
    AssertTrue('the proc trigger survives', Catalog.HasTrigger('proc'));
  finally
    Catalog.Free;
  end;
end;

procedure TSnippetTests.DefaultSeedWordExpandsEndToEnd;
var
  Adapter: TTySnippetKeyAdapter;
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  Offset: Integer;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('implementation', string(Doc.Text));
    AssertTrue('the fixture names the caret', Caret > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the seed lands them', 14, SeedDefaultSnippets(Catalog));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Doc.ReplaceText(Copy(Doc.Text, 1, Caret - 1) + 'for' +
          Copy(Doc.Text, Caret, MaxInt));
        Offset := Caret + 3;
        Expanded := Adapter.ExpandTriggerWordAtCaret(Doc, Offset, Error);
        AssertTrue('the seed word expands: ' + Error, Expanded);
        AssertTrue('the seed expand reports no error: ' + Error, Error = '');
        AssertTrue('the seed word is deleted',
          Pos('forimplementation', string(Doc.Text)) = 0);
        AssertTrue('the seed expansion inserts a loop',
          Pos('for ', string(Doc.Text)) > 0);
      finally
        Adapter.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.RegisteredContextKeepsBodyAfterImport;
var
  Catalog: TTySnippetCatalog;
begin
  Catalog := TTySnippetCatalog.Create;
  try
    Catalog.Register('onlyiface', [sicUnitInterface]);
    AssertTrue('the pre-registered body starts empty',
      Catalog.BodyOf('onlyiface') = '');
    AssertEquals('the fill returns one', 1,
      Catalog.ImportDci('[onlyiface | test]'#10 +
      'WriteLn;'#10));
    AssertTrue('the filled body lands',
      Pos('WriteLn', string(Catalog.BodyOf('onlyiface'))) > 0);
    AssertEquals('the refill returns zero', 0,
      Catalog.ImportDci('[onlyiface | test]'#10 +
      'WriteLn;'#10));
    AssertTrue('the first body survives refill',
      Pos('WriteLn', string(Catalog.BodyOf('onlyiface'))) > 0);
  finally
    Catalog.Free;
  end;
end;

procedure TSnippetTests.RegisteredContextListsOnlyAtInterface;
var
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Listed: TStringList;
begin
  WriteDoc('unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      Catalog.Register('onlyiface', [sicUnitInterface]);
      AssertEquals('the fill returns one', 1,
        Catalog.ImportDci('[onlyiface | test]'#10 +
        'WriteLn;'#10));
      AssertTrue('the filled body is present',
        Catalog.BodyOf('onlyiface') <> '');
      Caret := Pos('uses Classes;', string(Doc.Text));
      AssertTrue('the fixture names the interface caret',
        Caret > 0);
      Listed := Catalog.ApplicableAt(Doc, Caret);
      try
        AssertEquals('the interface caret lists one', 1,
          Listed.Count);
        AssertEquals('the interface caret lists onlyiface',
          'onlyiface', Listed[0]);
      finally
        Listed.Free;
      end;
      Caret := Pos('implementation', string(Doc.Text));
      AssertTrue('the fixture names the impl caret', Caret > 0);
      Listed := Catalog.ApplicableAt(Doc, Caret);
      try
        AssertEquals('the impl caret lists none', 0,
          Listed.Count);
      finally
        Listed.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.RegisteredContextExpandsImportedBody;
var
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
begin
  WriteDoc('unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10);
  Doc := LoadDoc;
  try
    Caret := Pos('uses Classes;', string(Doc.Text));
    AssertTrue('the fixture names the interface caret',
      Caret > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Catalog.Register('onlyiface', [sicUnitInterface]);
      AssertEquals('the fill returns one', 1,
        Catalog.ImportDci('[onlyiface | test]'#10 +
        'WriteLn;'#10));
      Session := nil;
      AssertTrue('the registered body expands: ' + Error,
        Catalog.ExpandImported(Doc, Caret, 'onlyiface',
        Session, Error));
      try
        AssertTrue('the expansion inserts the body',
          Pos('WriteLn', string(Doc.Text)) > 0);
      finally
        Session.Free;
      end;
    finally
      Catalog.Free;
    end;
  finally
    Doc.Free;
  end;
end;

procedure TSnippetTests.FreshSeedCountsStayUnchanged;
var
  Catalog: TTySnippetCatalog;
begin
  Catalog := TTySnippetCatalog.Create;
  try
    AssertEquals('the fresh seed lands them', 14,
      SeedDefaultSnippets(Catalog));
    AssertTrue('the for trigger is known',
      Catalog.HasTrigger('for'));
    AssertTrue('the for body is present',
      Catalog.BodyOf('for') <> '');
    AssertEquals('the second seed imports nothing', 0,
      SeedDefaultSnippets(Catalog));
    AssertTrue('the for trigger survives',
      Catalog.HasTrigger('for'));
  finally
    Catalog.Free;
  end;
end;

initialization
  RegisterTest(TSnippetTests);

end.
