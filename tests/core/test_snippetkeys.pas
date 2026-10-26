unit test_snippetkeys;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, LCLType,
  tyfpcode.core.document, tyfpcode.create.snippet,
  tyfpcode.ui.snippetkeys, test_support;

type
  TSnippetKeyTests = class(TTestCase)
  private
    FRoot: string;
    function DocPath: string;
    procedure WriteDoc(const ABytes: RawByteString);
    function LoadDoc: TTyDocument;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure KeyTabAdvancesJointSetAndConsumesKey;
    procedure KeyShiftTabRetreatsJointSetAndConsumesKey;
    procedure KeyEscapeCancelsSingleSessionAndConsumesKey;
    procedure KeyEscapeAcrossLivePairRefusesNamingSibling;
    procedure KeyEmptySetLeavesKeyUnconsumed;
    procedure KeyNilEntryRefusesNamingSession;
    procedure KeyOrdinaryKeyLeavesKeyUnconsumed;
    procedure RouteConsumedTabZeroesKey;
    procedure RouteFallthroughLeavesKeyUnchanged;
    procedure RouteRefusedNilEntryStillZeroesKeyNamingSession;
    procedure AttachSuccessThenTabConsumes;
    procedure AttachFailureLeavesFallthrough;
    procedure AttachNilDocumentRefusesWithoutTouching;
    procedure TriggerSuccessThenTabConsumes;
    procedure TriggerUnknownRefusesWithoutTouching;
    procedure TriggerNilDocumentRefusesWithoutTouching;
    procedure TriggerWordExpandDeletesWordAndAttaches;
    procedure TriggerWordUnknownLeavesKeyUnconsumed;
    procedure TriggerWordNoWordLeavesKeyUnconsumed;
    procedure TriggerWordNilDocumentRefuses;
    procedure TriggerWordsJointExpandAtBothCarets;
    procedure TriggerWordsMixedRefuseWithoutEditing;
    procedure TriggerWordsEmptySetRefuses;
    procedure TriggerWordsNilDocumentNamesIt;
    procedure TriggerWordContextMismatchRefusesWithoutEditing;
    procedure TriggerWordContextMatchExpands;
    procedure TriggerWordsJointContextMismatchRefusesWithoutEditing;
    procedure TriggerOffsetMixedLineEndings;
    procedure KeyAdapterRequiresCatalog;
  end;

implementation

procedure TSnippetKeyTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-snippetkeys-');
end;

procedure TSnippetKeyTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the snippet key temp directory is removed: ' +
    FailedPath, Removed);
end;

function TSnippetKeyTests.DocPath: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'demo.pas';
end;

procedure TSnippetKeyTests.WriteDoc(const ABytes: RawByteString);
begin
  WriteTestFile(DocPath, ABytes);
end;

function TSnippetKeyTests.LoadDoc: TTyDocument;
begin
  Result := TTyDocument.Load(DocPath);
end;

procedure TSnippetKeyTests.KeyTabAdvancesJointSetAndConsumesKey;
var
  Adapter: TTySnippetKeyAdapter;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Consumed: Boolean;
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
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Adapter.SetSessions(Sessions);
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Consumed := Adapter.HandleKey(VK_TAB, [], Error);
        AssertTrue('the window tab reaches the joint advance',
          Consumed);
        AssertTrue('the joint advance reports no error: ' + Error,
          Error = '');
        for Index := 0 to 1 do
        begin
          AssertEquals('the key tab reaches the second stop', 2,
            Sessions[Index].ActiveNumber);
          AssertEquals('the key caret lands on the second stop',
            Sessions[Index].Placeholders[1].Start,
            Sessions[Index].CaretOffset);
        end;
        AssertTrue('the key tab edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the key tab bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the key tab writes no file',
          Original, ReadTestFile(DocPath));
      finally
        Adapter.Free;
      end;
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

procedure TSnippetKeyTests.KeyShiftTabRetreatsJointSetAndConsumesKey;
var
  Adapter: TTySnippetKeyAdapter;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Consumed: Boolean;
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
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Adapter.SetSessions(Sessions);
        AssertTrue('the window tab reaches the joint advance: ' + Error,
          Adapter.HandleKey(VK_TAB, [], Error));
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Consumed := Adapter.HandleKey(VK_TAB, [ssShift], Error);
        AssertTrue('the window shift tab reaches the joint retreat',
          Consumed);
        AssertTrue('the joint retreat reports no error: ' + Error,
          Error = '');
        for Index := 0 to 1 do
        begin
          AssertEquals('the key shift tab returns to the first stop',
            1, Sessions[Index].ActiveNumber);
          AssertEquals('the key caret lands on the first stop',
            Sessions[Index].Placeholders[0].Start,
            Sessions[Index].CaretOffset);
        end;
        AssertTrue('the key shift tab edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the key shift tab bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the key shift tab writes no file',
          Original, ReadTestFile(DocPath));
      finally
        Adapter.Free;
      end;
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

procedure TSnippetKeyTests.KeyEscapeCancelsSingleSessionAndConsumesKey;
var
  Adapter: TTySnippetKeyAdapter;
  Before: UnicodeString;
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Consumed: Boolean;
  Doc: TTyDocument;
  Error: string;
  ExpandedVersion: QWord;
  Index: Integer;
  Original: RawByteString;
  Sessions: TTySnippetSessionArray;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('implementation', string(Doc.Text));
    AssertTrue('the fixture names the caret', Caret > 0);
    Before := Doc.Text;
    Catalog := TTySnippetCatalog.Create;
    try
      Sessions := nil;
      AssertTrue('one body expands one session: ' + Error,
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [Caret], Sessions, Error));
      AssertTrue('one caret returns one session',
        Length(Sessions) = 1);
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Adapter.SetSessions(Sessions);
        ExpandedVersion := Doc.Version;
        Consumed := Adapter.HandleKey(VK_ESCAPE, [], Error);
        AssertTrue('the window escape reaches the joint cancel',
          Consumed);
        AssertTrue('the joint cancel reports no error: ' + Error,
          Error = '');
        AssertFalse('the session ends on escape',
          Sessions[0].IsActive);
        AssertTrue('the escape removes the inserted range',
          Doc.Text = Before);
        AssertTrue('the escape cancel is one versioned edit',
          Doc.Version = ExpandedVersion + 1);
        AssertEquals('the key escape writes no file',
          Original, ReadTestFile(DocPath));
      finally
        Adapter.Free;
      end;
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

procedure TSnippetKeyTests.KeyEscapeAcrossLivePairRefusesNamingSibling;
var
  Adapter: TTySnippetKeyAdapter;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Consumed: Boolean;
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
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Adapter.SetSessions(Sessions);
        Consumed := Adapter.HandleKey(VK_ESCAPE, [], Error);
        AssertTrue('the refused escape stays consumed', Consumed);
        AssertTrue('the refusal names the second session: ' + Error,
          Pos('session 2', LowerCase(Error)) > 0);
        AssertTrue('the driver range is removed',
          Pos('WriteLn(x);implementation', string(Doc.Text)) = 0);
        AssertTrue('the ended sibling keeps its range',
          Pos('WriteLn(x);end.', string(Doc.Text)) > 0);
        AssertFalse('the driver ends on escape',
          Sessions[0].IsActive);
        AssertFalse('the ended sibling stays ended',
          Sessions[1].IsActive);
        AssertEquals('the refused escape writes no file',
          Original, ReadTestFile(DocPath));
      finally
        Adapter.Free;
      end;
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

procedure TSnippetKeyTests.KeyEmptySetLeavesKeyUnconsumed;
var
  Adapter: TTySnippetKeyAdapter;
  Catalog: TTySnippetCatalog;
  Consumed: Boolean;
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
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Consumed := Adapter.HandleKey(VK_TAB, [], Error);
        AssertFalse('no attached session leaves tab unconsumed',
          Consumed);
        AssertTrue('the fallthrough reports no error: ' + Error,
          Error = '');
        AssertTrue('the fallthrough edits nothing',
          Doc.Version = 0);
        AssertEquals('the fallthrough writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.KeyNilEntryRefusesNamingSession;
var
  Adapter: TTySnippetKeyAdapter;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Consumed: Boolean;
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
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Sessions[1].Free;
        Sessions[1] := nil;
        Adapter.SetSessions(Sessions);
        Consumed := Adapter.HandleKey(VK_TAB, [], Error);
        AssertTrue('the refused tab stays consumed', Consumed);
        AssertTrue('the refusal names the second session: ' + Error,
          Pos('session 2', LowerCase(Error)) > 0);
        AssertTrue('the driver stays active after the refusal',
          Sessions[0].IsActive);
        AssertTrue('the refused tab edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the refused tab bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the refused tab writes no file',
          Original, ReadTestFile(DocPath));
      finally
        Adapter.Free;
      end;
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

procedure TSnippetKeyTests.KeyOrdinaryKeyLeavesKeyUnconsumed;
var
  Adapter: TTySnippetKeyAdapter;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Consumed: Boolean;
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
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Adapter.SetSessions(Sessions);
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Consumed := Adapter.HandleKey(VK_RETURN, [], Error);
        AssertFalse('an ordinary key leaves the set unconsumed',
          Consumed);
        AssertTrue('the fallthrough reports no error: ' + Error,
          Error = '');
        for Index := 0 to 1 do
          AssertTrue('the set stays active after the fallthrough',
            Sessions[Index].IsActive);
        AssertTrue('the fallthrough edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the fallthrough bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the fallthrough writes no file',
          Original, ReadTestFile(DocPath));
      finally
        Adapter.Free;
      end;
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

procedure TSnippetKeyTests.RouteConsumedTabZeroesKey;
var
  Adapter: TTySnippetKeyAdapter;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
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
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Adapter.SetSessions(Sessions);
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertTrue('the routed tab is consumed', Routed);
        AssertEquals('the routed tab zeroes the key', 0, Integer(Key));
        AssertTrue('the routed advance reports no error: ' + Error,
          Error = '');
        for Index := 0 to 1 do
        begin
          AssertEquals('the routed tab reaches the second stop', 2,
            Sessions[Index].ActiveNumber);
          AssertEquals('the routed caret lands on the second stop',
            Sessions[Index].Placeholders[1].Start,
            Sessions[Index].CaretOffset);
        end;
        AssertTrue('the routed tab edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the routed tab bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the routed tab writes no file',
          Original, ReadTestFile(DocPath));
      finally
        Adapter.Free;
      end;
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

procedure TSnippetKeyTests.RouteFallthroughLeavesKeyUnchanged;
var
  Adapter: TTySnippetKeyAdapter;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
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
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Adapter.SetSessions(Sessions);
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Key := VK_RETURN;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertFalse('an ordinary routed key leaves the set unconsumed',
          Routed);
        AssertEquals('the routed return keeps its value', 13,
          Integer(Key));
        AssertTrue('the routed return keeps its code',
          Key = VK_RETURN);
        AssertTrue('the routed fallthrough reports no error: ' + Error,
          Error = '');
        for Index := 0 to 1 do
          AssertTrue('the set stays active after the routed fallthrough',
            Sessions[Index].IsActive);
        AssertTrue('the routed fallthrough edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the routed fallthrough bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the routed fallthrough writes no file',
          Original, ReadTestFile(DocPath));
      finally
        Adapter.Free;
      end;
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

procedure TSnippetKeyTests.RouteRefusedNilEntryStillZeroesKeyNamingSession;
var
  Adapter: TTySnippetKeyAdapter;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Index: Integer;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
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
        Catalog.ExpandAtCarets(Doc, 'WriteLn(${1:x});',
          [CaretOne, CaretTwo], Sessions, Error));
      AssertTrue('both carets return a session',
        Length(Sessions) = 2);
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Sessions[1].Free;
        Sessions[1] := nil;
        Adapter.SetSessions(Sessions);
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertTrue('the refused routed tab stays consumed', Routed);
        AssertEquals('the refused routed tab zeroes the key', 0,
          Integer(Key));
        AssertTrue('the routed refusal names the second session: ' +
          Error, Pos('session 2', LowerCase(Error)) > 0);
        AssertTrue('the driver stays active after the routed refusal',
          Sessions[0].IsActive);
        AssertTrue('the refused routed tab edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the refused routed tab bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the refused routed tab writes no file',
          Original, ReadTestFile(DocPath));
      finally
        Adapter.Free;
      end;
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

procedure TSnippetKeyTests.TriggerSuccessThenTabConsumes;
var
  Adapter: TTySnippetKeyAdapter;
  Attached: Boolean;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
  TextAttached: UnicodeString;
  VersionAttached: QWord;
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
      AssertEquals('the wln import returns one', 1,
        Catalog.ImportDci('[wln | write line]'#10 +
        'WriteLn(${1:x}, ${2:y});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Key := VK_TAB;
        AssertFalse('a fresh adapter leaves the tab unconsumed',
          Adapter.RouteEditorKey(Key, [], Error));
        AssertEquals('a fresh tab keeps its value', 9,
          Integer(Key));
        Attached := Adapter.AttachTriggerSessions(Doc,
          'wln', [CaretOne, CaretTwo], Error);
        AssertTrue('the trigger attach succeeds: ' + Error,
          Attached);
        AssertTrue('the trigger attach reports no error: ' + Error,
          Error = '');
        TextAttached := Doc.Text;
        VersionAttached := Doc.Version;
        AssertTrue('the trigger attach inserts the snippet text',
          Pos('WriteLn(', string(TextAttached)) > 0);
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertTrue('the tab after trigger attach is consumed',
          Routed);
        AssertEquals('the tab after trigger attach zeroes the key', 0,
          Integer(Key));
        AssertTrue('the advance reports no error: ' + Error,
          Error = '');
        AssertTrue('the tab after trigger attach edits no further text',
          Doc.Text = TextAttached);
        AssertTrue('the tab after trigger attach bumps no version',
          Doc.Version = VersionAttached);
        AssertEquals('the trigger attach plus tab writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerUnknownRefusesWithoutTouching;
var
  Adapter: TTySnippetKeyAdapter;
  Attached: Boolean;
  CaretOne: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    AssertTrue('the fixture names the caret', CaretOne > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the wln import returns one', 1,
        Catalog.ImportDci('[wln | write line]'#10 +
        'WriteLn(${1:x}, ${2:y});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Attached := Adapter.AttachTriggerSessions(Doc,
          'missing', [CaretOne], Error);
        AssertFalse('the unknown trigger attach refuses',
          Attached);
        AssertTrue('the refusal names the trigger: ' + Error,
          Pos('trigger', LowerCase(Error)) > 0);
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertFalse('the tab after refusal stays unconsumed',
          Routed);
        AssertEquals('the tab after refusal keeps its value', 9,
          Integer(Key));
        AssertTrue('the fallthrough reports no error: ' + Error,
          Error = '');
        AssertTrue('the refused trigger attach edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the refused trigger attach bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the refused trigger attach writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerNilDocumentRefusesWithoutTouching;
var
  Adapter: TTySnippetKeyAdapter;
  Attached: Boolean;
  Catalog: TTySnippetCatalog;
  Error: string;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Catalog := TTySnippetCatalog.Create;
  try
    AssertEquals('the wln import returns one', 1,
      Catalog.ImportDci('[wln | write line]'#10 +
      'WriteLn(${1:x}, ${2:y});'#10));
    Adapter := TTySnippetKeyAdapter.Create(Catalog);
    try
      Attached := Adapter.AttachTriggerSessions(nil,
        'wln', [1], Error);
      AssertFalse('the nil document trigger attach refuses',
        Attached);
      AssertTrue('the refusal names the document: ' + Error,
        Pos('document', LowerCase(Error)) > 0);
      Key := VK_TAB;
      Routed := Adapter.RouteEditorKey(Key, [], Error);
      AssertFalse('the tab after nil refusal stays unconsumed',
        Routed);
      AssertEquals('the tab after nil refusal keeps its value', 9,
        Integer(Key));
      AssertEquals('the nil trigger attach writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Adapter.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TSnippetKeyTests.TriggerWordExpandDeletesWordAndAttaches;
var
  Adapter: TTySnippetKeyAdapter;
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  Key: Word;
  Offset: Integer;
  Original: RawByteString;
  Routed: Boolean;
  TextExpanded: UnicodeString;
  VersionExpanded: QWord;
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
      AssertEquals('the wln import returns one', 1,
        Catalog.ImportDci('[wln | write line]'#10 +
        'WriteLn(${1:x}, ${2:y});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Doc.ReplaceText(Copy(Doc.Text, 1, Caret - 1) + 'wln' +
          Copy(Doc.Text, Caret, MaxInt));
        AssertTrue('the typed word bumps one version',
          Doc.Version = 1);
        Offset := Caret + 3;
        AssertTrue('the offset sits after the typed word',
          Copy(Doc.Text, Offset - 3, 3) = 'wln');
        Expanded := Adapter.ExpandTriggerWordAtCaret(Doc, Offset,
          Error);
        AssertTrue('the typed word expands: ' + Error, Expanded);
        AssertTrue('the word expand reports no error: ' + Error,
          Error = '');
        AssertTrue('the expand deletes the typed word',
          Pos('wlnimplementation', string(Doc.Text)) = 0);
        AssertTrue('the expand inserts the snippet text',
          Pos('WriteLn(', string(Doc.Text)) > 0);
        AssertTrue('the typed word plus delete plus expand bumps three versions',
          Doc.Version = 3);
        TextExpanded := Doc.Text;
        VersionExpanded := Doc.Version;
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertTrue('the tab after word expand is consumed', Routed);
        AssertEquals('the tab after word expand zeroes the key', 0,
          Integer(Key));
        AssertTrue('the advance reports no error: ' + Error,
          Error = '');
        AssertTrue('the tab after word expand edits no text',
          Doc.Text = TextExpanded);
        AssertTrue('the tab after word expand bumps no version',
          Doc.Version = VersionExpanded);
        AssertEquals('the word expand plus tab writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerWordUnknownLeavesKeyUnconsumed;
var
  Adapter: TTySnippetKeyAdapter;
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  Key: Word;
  Offset: Integer;
  Original: RawByteString;
  Routed: Boolean;
  TextInserted: UnicodeString;
  VersionInserted: QWord;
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
      AssertEquals('the wln import returns one', 1,
        Catalog.ImportDci('[wln | write line]'#10 +
        'WriteLn(${1:x}, ${2:y});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Doc.ReplaceText(Copy(Doc.Text, 1, Caret - 1) + 'zzz' +
          Copy(Doc.Text, Caret, MaxInt));
        TextInserted := Doc.Text;
        VersionInserted := Doc.Version;
        AssertTrue('the typed word bumps one version',
          VersionInserted = 1);
        Offset := Caret + 3;
        AssertTrue('the offset sits after the typed word',
          Copy(Doc.Text, Offset - 3, 3) = 'zzz');
        Expanded := Adapter.ExpandTriggerWordAtCaret(Doc, Offset,
          Error);
        AssertFalse('the unknown word refuses', Expanded);
        AssertTrue('the unknown word reports no error: ' + Error,
          Error = '');
        AssertTrue('the unknown word deletes no text',
          Doc.Text = TextInserted);
        AssertTrue('the unknown word bumps no version',
          Doc.Version = VersionInserted);
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertFalse('the tab after unknown word stays unconsumed',
          Routed);
        AssertEquals('the tab after unknown word keeps its value',
          9, Integer(Key));
        AssertTrue('the fallthrough reports no error: ' + Error,
          Error = '');
        AssertTrue('the tab after unknown word edits no text',
          Doc.Text = TextInserted);
        AssertTrue('the tab after unknown word bumps no version',
          Doc.Version = VersionInserted);
        AssertEquals('the unknown word plus tab writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerWordNoWordLeavesKeyUnconsumed;
var
  Adapter: TTySnippetKeyAdapter;
  Caret: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  Key: Word;
  Offset: Integer;
  Original: RawByteString;
  Routed: Boolean;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Caret := Pos('implementation', string(Doc.Text));
    AssertTrue('the fixture names the caret', Caret > 0);
    TextBefore := Doc.Text;
    VersionBefore := Doc.Version;
    AssertTrue('a fresh document starts at version zero',
      VersionBefore = 0);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the wln import returns one', 1,
        Catalog.ImportDci('[wln | write line]'#10 +
        'WriteLn(${1:x}, ${2:y});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Offset := Caret;
        AssertTrue('the caret sits at a line start',
          Doc.Text[Offset - 1] = #10);
        Expanded := Adapter.ExpandTriggerWordAtCaret(Doc, Offset,
          Error);
        AssertFalse('the line start word refuses', Expanded);
        AssertTrue('the line start reports no error: ' + Error,
          Error = '');
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertFalse('the tab after line start stays unconsumed',
          Routed);
        AssertEquals('the tab after line start keeps its value', 9,
          Integer(Key));
        AssertTrue('the fallthrough reports no error: ' + Error,
          Error = '');
        AssertTrue('the line start edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the line start bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the line start plus tab writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerWordNilDocumentRefuses;
var
  Adapter: TTySnippetKeyAdapter;
  Catalog: TTySnippetCatalog;
  Error: string;
  Expanded: Boolean;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Catalog := TTySnippetCatalog.Create;
  try
    AssertEquals('the wln import returns one', 1,
      Catalog.ImportDci('[wln | write line]'#10 +
      'WriteLn(${1:x}, ${2:y});'#10));
    Adapter := TTySnippetKeyAdapter.Create(Catalog);
    try
      Expanded := Adapter.ExpandTriggerWordAtCaret(nil, 1, Error);
      AssertFalse('the nil document word refuses', Expanded);
      AssertTrue('the refusal names the document: ' + Error,
        Pos('document', LowerCase(Error)) > 0);
      Key := VK_TAB;
      Routed := Adapter.RouteEditorKey(Key, [], Error);
      AssertFalse('the tab after nil refusal stays unconsumed',
        Routed);
      AssertEquals('the tab after nil refusal keeps its value', 9,
        Integer(Key));
      AssertEquals('the nil word attach writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Adapter.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TSnippetKeyTests.TriggerWordsJointExpandAtBothCarets;
var
  Adapter: TTySnippetKeyAdapter;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  Key: Word;
  OffsetOne: Integer;
  OffsetTwo: Integer;
  Original: RawByteString;
  Routed: Boolean;
  Spot: Integer;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'begin'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Spot := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the second spot', Spot > 0);
    Doc.ReplaceText(Copy(Doc.Text, 1, Spot - 1) + 'wln ' +
      Copy(Doc.Text, Spot, MaxInt));
    Spot := Pos('begin', string(Doc.Text));
    AssertTrue('the fixture names the first spot', Spot > 0);
    Doc.ReplaceText(Copy(Doc.Text, 1, Spot - 1) + 'wln ' +
      Copy(Doc.Text, Spot, MaxInt));
    AssertTrue('the two typed words bump two versions',
      Doc.Version = 2);
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the wln import returns one', 1,
        Catalog.ImportDci('[wln | write line]'#10 +
        'WriteLn(${1:x}, ${2:y});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        OffsetOne := Pos('wln begin', string(Doc.Text)) + 3;
        OffsetTwo := Pos('wln end.', string(Doc.Text)) + 3;
        AssertTrue('the fixture names the first offset',
          OffsetOne > 3);
        AssertTrue('the fixture names the second offset',
          OffsetTwo > 3);
        Expanded := Adapter.ExpandTriggerWordAtCarets(Doc,
          [OffsetOne, OffsetTwo], Error);
        AssertTrue('the joint words expand: ' + Error, Expanded);
        AssertTrue('the joint expand reports no error: ' + Error,
          Error = '');
        AssertTrue('the joint expand deletes both words',
          Pos('wln', string(Doc.Text)) = 0);
        AssertTrue('the joint expand inserts both snippets',
          Pos('WriteLn(', string(Doc.Text)) > 0);
        AssertTrue('the joint delete plus expand bumps two versions',
          Doc.Version = 4);
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertTrue('the tab after joint expand is consumed', Routed);
        AssertEquals('the tab after joint expand zeroes the key', 0,
          Integer(Key));
        AssertEquals('the joint words plus tab writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerWordsMixedRefuseWithoutEditing;
var
  Adapter: TTySnippetKeyAdapter;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  Key: Word;
  OffsetOne: Integer;
  OffsetTwo: Integer;
  Original: RawByteString;
  Routed: Boolean;
  Spot: Integer;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Spot := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the second spot', Spot > 0);
    Doc.ReplaceText(Copy(Doc.Text, 1, Spot - 1) + 'zzz ' +
      Copy(Doc.Text, Spot, MaxInt));
    Spot := Pos('implementation', string(Doc.Text));
    AssertTrue('the fixture names the first spot', Spot > 0);
    Doc.ReplaceText(Copy(Doc.Text, 1, Spot - 1) + 'wln ' +
      Copy(Doc.Text, Spot, MaxInt));
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the wln import returns one', 1,
        Catalog.ImportDci('[wln | write line]'#10 +
        'WriteLn(${1:x}, ${2:y});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        OffsetOne := Pos('wln implementation', string(Doc.Text)) + 3;
        OffsetTwo := Pos('zzz end.', string(Doc.Text)) + 3;
        Expanded := Adapter.ExpandTriggerWordAtCarets(Doc,
          [OffsetOne, OffsetTwo], Error);
        AssertFalse('the mixed words refuse', Expanded);
        AssertTrue('the mixed words report no error: ' + Error,
          Error = '');
        AssertTrue('the mixed words edit no text',
          Doc.Text = TextBefore);
        AssertTrue('the mixed words bump no version',
          Doc.Version = VersionBefore);
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertFalse('the tab after mixed words stays unconsumed',
          Routed);
        AssertEquals('the mixed words plus tab writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerWordsEmptySetRefuses;
var
  Adapter: TTySnippetKeyAdapter;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  Original: RawByteString;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Catalog := TTySnippetCatalog.Create;
    try
      AssertEquals('the wln import returns one', 1,
        Catalog.ImportDci('[wln | write line]'#10 +
        'WriteLn(${1:x}, ${2:y});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Expanded := Adapter.ExpandTriggerWordAtCarets(Doc, [], Error);
        AssertFalse('the empty caret set refuses', Expanded);
        AssertTrue('the empty set reports no error: ' + Error,
          Error = '');
        AssertTrue('the empty set edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the empty set bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the empty set writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerWordsNilDocumentNamesIt;
var
  Adapter: TTySnippetKeyAdapter;
  Catalog: TTySnippetCatalog;
  Error: string;
  Expanded: Boolean;
  Original: RawByteString;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Catalog := TTySnippetCatalog.Create;
  try
    AssertEquals('the wln import returns one', 1,
      Catalog.ImportDci('[wln | write line]'#10 +
      'WriteLn(${1:x}, ${2:y});'#10));
    Adapter := TTySnippetKeyAdapter.Create(Catalog);
    try
      Expanded := Adapter.ExpandTriggerWordAtCarets(nil, [1], Error);
      AssertFalse('the nil document joint words refuse', Expanded);
      AssertTrue('the refusal names the document: ' + Error,
        Pos('document', LowerCase(Error)) > 0);
    finally
      Adapter.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TSnippetKeyTests.TriggerWordContextMismatchRefusesWithoutEditing;
var
  Adapter: TTySnippetKeyAdapter;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  Offset: Integer;
  Original: RawByteString;
  Spot: Integer;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'begin'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Spot := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the spot', Spot > 0);
    Doc.ReplaceText(Copy(Doc.Text, 1, Spot - 1) + 'ifaceonly ' +
      Copy(Doc.Text, Spot, MaxInt));
    Catalog := TTySnippetCatalog.Create;
    try
      Catalog.Register('ifaceonly', [sicUnitInterface]);
      AssertEquals('the ifaceonly import returns one', 1,
        Catalog.ImportDci('[ifaceonly | face]'#10 +
        'WriteLn(${1:x});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Offset := Pos('ifaceonly end.', string(Doc.Text)) + 9;
        AssertTrue('the caret sits after the typed word',
          Copy(Doc.Text, Offset - 9, 9) = 'ifaceonly');
        Expanded := Adapter.ExpandTriggerWordAtCaret(Doc, Offset,
          Error);
        AssertFalse('the mismatched trigger refuses', Expanded);
        AssertTrue('the refusal reports no error: ' + Error,
          Error = '');
        AssertTrue('the refusal edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the refusal bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the refusal writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerWordContextMatchExpands;
var
  Adapter: TTySnippetKeyAdapter;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  Offset: Integer;
  Original: RawByteString;
  Spot: Integer;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Spot := Pos('uses Classes', string(Doc.Text));
    AssertTrue('the fixture names the interface spot', Spot > 0);
    Doc.ReplaceText(Copy(Doc.Text, 1, Spot - 1) + 'ifaceonly ' +
      Copy(Doc.Text, Spot, MaxInt));
    Catalog := TTySnippetCatalog.Create;
    try
      Catalog.Register('ifaceonly', [sicUnitInterface]);
      AssertEquals('the ifaceonly import returns one', 1,
        Catalog.ImportDci('[ifaceonly | face]'#10 +
        'WriteLn(${1:x});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Offset := Pos('ifaceonly uses', string(Doc.Text)) + 9;
        AssertTrue('the caret sits after the typed word',
          Copy(Doc.Text, Offset - 9, 9) = 'ifaceonly');
        Expanded := Adapter.ExpandTriggerWordAtCaret(Doc, Offset,
          Error);
        AssertTrue('the matched trigger expands: ' + Error,
          Expanded);
        AssertTrue('the expansion reports no error: ' + Error,
          Error = '');
        AssertTrue('the expansion deletes the typed word',
          Pos('ifaceonly', string(Doc.Text)) = 0);
        AssertTrue('the expansion inserts the snippet text',
          Pos('WriteLn(', string(Doc.Text)) > 0);
        AssertTrue('the delete plus expand bumps two versions',
          Doc.Version = VersionBefore + 2);
        AssertEquals('the expansion writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerWordsJointContextMismatchRefusesWithoutEditing;
var
  Adapter: TTySnippetKeyAdapter;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Expanded: Boolean;
  OffsetOne: Integer;
  OffsetTwo: Integer;
  Original: RawByteString;
  Spot: Integer;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'begin'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    Spot := Pos('uses Classes', string(Doc.Text));
    AssertTrue('the fixture names the interface spot', Spot > 0);
    Doc.ReplaceText(Copy(Doc.Text, 1, Spot - 1) + 'ifaceonly ' +
      Copy(Doc.Text, Spot, MaxInt));
    Spot := Pos('end.', string(Doc.Text));
    AssertTrue('the fixture names the second spot', Spot > 0);
    Doc.ReplaceText(Copy(Doc.Text, 1, Spot - 1) + 'ifaceonly ' +
      Copy(Doc.Text, Spot, MaxInt));
    Catalog := TTySnippetCatalog.Create;
    try
      Catalog.Register('ifaceonly', [sicUnitInterface]);
      AssertEquals('the ifaceonly import returns one', 1,
        Catalog.ImportDci('[ifaceonly | face]'#10 +
        'WriteLn(${1:x});'#10));
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        OffsetOne := Pos('ifaceonly uses', string(Doc.Text)) + 9;
        OffsetTwo := Pos('ifaceonly end.', string(Doc.Text)) + 9;
        AssertTrue('the first caret sits after the word',
          Copy(Doc.Text, OffsetOne - 9, 9) = 'ifaceonly');
        AssertTrue('the second caret sits after the word',
          Copy(Doc.Text, OffsetTwo - 9, 9) = 'ifaceonly');
        Expanded := Adapter.ExpandTriggerWordAtCarets(Doc,
          [OffsetOne, OffsetTwo], Error);
        AssertFalse('the joint mismatched words refuse', Expanded);
        AssertTrue('the joint refusal reports no error: ' + Error,
          Error = '');
        AssertTrue('the joint refusal edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the joint refusal bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the joint refusal writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.TriggerOffsetMixedLineEndings;
var
  Mixed: UnicodeString;
begin
  Mixed := 'a'#13#10'b'#10'c';
  AssertEquals('line 1 column 1 reaches the a', 1,
    SnippetOffsetFromLineColumn(Mixed, 1, 1));
  AssertEquals('line 1 end column reaches the cr', 2,
    SnippetOffsetFromLineColumn(Mixed, 1, 2));
  AssertEquals('line 2 column 1 skips the crlf', 4,
    SnippetOffsetFromLineColumn(Mixed, 2, 1));
  AssertEquals('line 2 end column reaches the lf', 5,
    SnippetOffsetFromLineColumn(Mixed, 2, 2));
  AssertEquals('line 3 column 1 reaches the c', 6,
    SnippetOffsetFromLineColumn(Mixed, 3, 1));
  AssertEquals('line 3 end column reaches past the c', 7,
    SnippetOffsetFromLineColumn(Mixed, 3, 2));
  AssertEquals('an oversized line clamps past the text', 7,
    SnippetOffsetFromLineColumn(Mixed, 99, 1));
  AssertEquals('an oversized line and column stays past the text',
    7, SnippetOffsetFromLineColumn(Mixed, 99, 99));
end;

procedure TSnippetKeyTests.KeyAdapterRequiresCatalog;
var
  Adapter: TTySnippetKeyAdapter;
  Raised: Boolean;
begin
  Raised := False;
  Adapter := nil;
  try
    Adapter := TTySnippetKeyAdapter.Create(nil);
  except
    on E: EArgumentNilException do
      Raised := True;
  end;
  if Assigned(Adapter) then
    Adapter.Free;
  AssertTrue('the key adapter requires a catalog', Raised);
end;

procedure TSnippetKeyTests.AttachSuccessThenTabConsumes;
var
  Adapter: TTySnippetKeyAdapter;
  Attached: Boolean;
  CaretOne: Integer;
  CaretTwo: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
  TextAttached: UnicodeString;
  VersionAttached: QWord;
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
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        Key := VK_TAB;
        AssertFalse('a fresh adapter leaves the tab unconsumed',
          Adapter.RouteEditorKey(Key, [], Error));
        AssertEquals('a fresh tab keeps its value', 9,
          Integer(Key));
        Attached := Adapter.AttachExpandedSessions(Doc,
          'WriteLn(${1:x}, ${2:y});', [CaretOne, CaretTwo],
          Error);
        AssertTrue('the consistent expand attaches: ' + Error,
          Attached);
        AssertTrue('the attach reports no error: ' + Error,
          Error = '');
        TextAttached := Doc.Text;
        VersionAttached := Doc.Version;
        AssertTrue('the attach inserts the snippet text',
          Pos('WriteLn(', string(TextAttached)) > 0);
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertTrue('the tab after attach is consumed', Routed);
        AssertEquals('the tab after attach zeroes the key', 0,
          Integer(Key));
        AssertTrue('the advance reports no error: ' + Error,
          Error = '');
        AssertTrue('the tab after attach edits no further text',
          Doc.Text = TextAttached);
        AssertTrue('the tab after attach bumps no version',
          Doc.Version = VersionAttached);
        AssertEquals('the attach plus tab writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.AttachFailureLeavesFallthrough;
var
  Adapter: TTySnippetKeyAdapter;
  Attached: Boolean;
  CaretOne: Integer;
  Catalog: TTySnippetCatalog;
  Doc: TTyDocument;
  Error: string;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Doc := LoadDoc;
  try
    CaretOne := Pos('implementation', string(Doc.Text));
    AssertTrue('the fixture names the first caret', CaretOne > 0);
    Catalog := TTySnippetCatalog.Create;
    try
      Adapter := TTySnippetKeyAdapter.Create(Catalog);
      try
        TextBefore := Doc.Text;
        VersionBefore := Doc.Version;
        Attached := Adapter.AttachExpandedSessions(Doc,
          'WriteLn(${1:x});', [CaretOne, CaretOne], Error);
        AssertFalse('the duplicate caret attach refuses',
          Attached);
        AssertTrue('the refusal names the caret: ' + Error,
          Pos('repeats', LowerCase(Error)) > 0);
        Key := VK_TAB;
        Routed := Adapter.RouteEditorKey(Key, [], Error);
        AssertFalse('the tab after refusal stays unconsumed',
          Routed);
        AssertEquals('the tab after refusal keeps its value', 9,
          Integer(Key));
        AssertTrue('the fallthrough reports no error: ' + Error,
          Error = '');
        AssertTrue('the refused attach edits no text',
          Doc.Text = TextBefore);
        AssertTrue('the refused attach bumps no version',
          Doc.Version = VersionBefore);
        AssertEquals('the refused attach writes no file',
          Original, ReadTestFile(DocPath));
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

procedure TSnippetKeyTests.AttachNilDocumentRefusesWithoutTouching;
var
  Adapter: TTySnippetKeyAdapter;
  Attached: Boolean;
  Catalog: TTySnippetCatalog;
  Error: string;
  Key: Word;
  Original: RawByteString;
  Routed: Boolean;
begin
  Original := 'unit demo;'#10'interface'#10'uses Classes;'#10 +
    'implementation'#10'end.'#10;
  WriteDoc(Original);
  Catalog := TTySnippetCatalog.Create;
  try
    Adapter := TTySnippetKeyAdapter.Create(Catalog);
    try
      Attached := Adapter.AttachExpandedSessions(nil,
        'WriteLn(${1:x});', [1], Error);
      AssertFalse('the nil document attach refuses', Attached);
      AssertTrue('the refusal names the document: ' + Error,
        Pos('document', LowerCase(Error)) > 0);
      Key := VK_TAB;
      Routed := Adapter.RouteEditorKey(Key, [], Error);
      AssertFalse('the tab after nil refusal stays unconsumed',
        Routed);
      AssertEquals('the tab after nil refusal keeps its value', 9,
        Integer(Key));
      AssertEquals('the nil attach writes no file',
        Original, ReadTestFile(DocPath));
    finally
      Adapter.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

initialization
  RegisterTest(TSnippetKeyTests);

end.
