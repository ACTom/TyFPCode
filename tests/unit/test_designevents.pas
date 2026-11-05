unit test_designevents;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.documentstore, tyfpcode.core.workspaceedit,
  tyfpcode.design.events;

type
  TDesignerEventPlannerTests = class(TTestCase)
  private
    FRoot: string;
    function FilePath(const AName: string): string;
    function LineOf(const AText, AFragment: string): Integer;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure FreshHandlerEditInsertsDeclPlusBody;
    procedure DuplicateHandlerGainsDigit;
    procedure MissingClassAnchorRefuses;
    procedure CandidatesListClickMethodButNotPlainProcedures;
    procedure RenameSwapsDeclarationLine;
    procedure ReferencedNameRefusesNamingBlocker;
  end;

implementation

const
  FreshPasUnit =
    'unit m19form;' + #13#10 +
    '' + #13#10 +
    '{$mode objfpc}{$H+}' + #13#10 +
    '' + #13#10 +
    'interface' + #13#10 +
    '' + #13#10 +
    'uses' + #13#10 +
    '  Classes, SysUtils;' + #13#10 +
    '' + #13#10 +
    'type' + #13#10 +
    '  TM19Form = class(TObject)' + #13#10 +
    '    M19Button: TATButton;' + #13#10 +
    '  end;' + #13#10 +
    '' + #13#10 +
    'var' + #13#10 +
    '  M19Form: TM19Form;' + #13#10 +
    '' + #13#10 +
    'implementation' + #13#10 +
    '' + #13#10 +
    'end.' + #13#10;
  FullPasUnit =
    'unit m19form;' + #13#10 +
    '' + #13#10 +
    '{$mode objfpc}{$H+}' + #13#10 +
    '' + #13#10 +
    'interface' + #13#10 +
    '' + #13#10 +
    'uses' + #13#10 +
    '  Classes, SysUtils;' + #13#10 +
    '' + #13#10 +
    'type' + #13#10 +
    '  TM19Form = class(TObject)' + #13#10 +
    '    M19Button: TATButton;' + #13#10 +
    '    procedure M19ButtonClick(Sender: TObject);' + #13#10 +
    '    procedure PlainHelper;' + #13#10 +
    '  end;' + #13#10 +
    '' + #13#10 +
    'var' + #13#10 +
    '  M19Form: TM19Form;' + #13#10 +
    '' + #13#10 +
    'implementation' + #13#10 +
    '' + #13#10 +
    'procedure TM19Form.M19ButtonClick(Sender: TObject);' + #13#10 +
    'begin' + #13#10 +
    'end;' + #13#10 +
    '' + #13#10 +
    'procedure PlainHelper;' + #13#10 +
    'begin' + #13#10 +
    'end;' + #13#10 +
    '' + #13#10 +
    'procedure Other(X: Integer);' + #13#10 +
    'begin' + #13#10 +
    'end;' + #13#10 +
    '' + #13#10 +
    'end.' + #13#10;
  NoClassPasUnit =
    'unit m19lonely;' + #13#10 +
    '' + #13#10 +
    'interface' + #13#10 +
    '' + #13#10 +
    'implementation' + #13#10 +
    '' + #13#10 +
    'end.' + #13#10;
  NoFinalPasUnit =
    'unit m19form;' + #13#10 +
    '' + #13#10 +
    '{$mode objfpc}{$H+}' + #13#10 +
    '' + #13#10 +
    'interface' + #13#10 +
    '' + #13#10 +
    'uses' + #13#10 +
    '  Classes, SysUtils;' + #13#10 +
    '' + #13#10 +
    'type' + #13#10 +
    '  TM19Form = class(TObject)' + #13#10 +
    '    M19Button: TATButton;' + #13#10 +
    '  end;' + #13#10 +
    '' + #13#10 +
    'var' + #13#10 +
    '  M19Form: TM19Form;' + #13#10 +
    '' + #13#10 +
    'implementation' + #13#10 +
    '' + #13#10 +
    'end;' + #13#10;
  ReferencedPasUnit =
    'unit m19form;' + #13#10 +
    '' + #13#10 +
    '{$mode objfpc}{$H+}' + #13#10 +
    '' + #13#10 +
    'interface' + #13#10 +
    '' + #13#10 +
    'uses' + #13#10 +
    '  Classes, SysUtils;' + #13#10 +
    '' + #13#10 +
    'type' + #13#10 +
    '  TM19Form = class(TObject)' + #13#10 +
    '    M19Button: TATButton;' + #13#10 +
    '  end;' + #13#10 +
    '' + #13#10 +
    'var' + #13#10 +
    '  M19Form: TM19Form;' + #13#10 +
    '' + #13#10 +
    'implementation' + #13#10 +
    '' + #13#10 +
    'procedure TM19Form.M19Setup;' + #13#10 +
    'begin' + #13#10 +
    '  M19Button.Caption := ''Hi'';' + #13#10 +
    'end;' + #13#10 +
    '' + #13#10 +
    'end.' + #13#10;

procedure TDesignerEventPlannerTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('ty fpcode designevents ');
end;

procedure TDesignerEventPlannerTests.TearDown;
var
  FailedPath: string;
begin
  AssertTrue('The edit tree must be removable',
    RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TDesignerEventPlannerTests.FilePath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
end;

function TDesignerEventPlannerTests.LineOf(const AText,
  AFragment: string): Integer;
var
  Rest: string;
  BreakAt: Integer;
begin
  Result := 1;
  Rest := AText;
  while Rest <> '' do
  begin
    BreakAt := Pos(#10, Rest);
    if BreakAt = 0 then
    begin
      if Pos(AFragment, Rest) > 0 then
        Exit;
      Break;
    end;
    if Pos(AFragment, Copy(Rest, 1, BreakAt - 1)) > 0 then
      Exit;
    Rest := Copy(Rest, BreakAt + 1, MaxInt);
    Inc(Result);
  end;
  Result := -1;
end;

procedure TDesignerEventPlannerTests.FreshHandlerEditInsertsDeclPlusBody;
var
  AfterText: UnicodeString;
  BodyPos, ClassEndPos, DeclPos, FinalEndPos: Integer;
  Edit: TTyWorkspaceEdit;
  HandlerName: string;
  Reason: string;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
  UnitText: string;
begin
  WriteTestFile(FilePath('m19.pas'), RawByteString(FreshPasUnit));
  Store := TTyDocumentStore.Create;
  try
    Store.Open(FilePath('m19.pas'));
    UnitText := string(Store.Documents[0].Text);
    HandlerName := TTyDesignerEventPlanner.ProposeHandlerName(
      'M19Button', 'OnClick', UnitText);
    AssertEquals('a fresh event proposes the plain handler name',
      'M19ButtonClick', HandlerName);
    AssertTrue('a fresh handler builds its pascal half',
      TTyDesignerEventPlanner.BuildPasFileEdit(FilePath('m19.pas'),
        UnitText, 'M19Button', 'OnClick', HandlerName,
        Store.Documents[0].Version, Edit, Reason));
    AssertEquals('the edit touches one file', 1, Length(Edit.Files));
    AssertEquals('the edit carries a declaration plus a body', 2,
      Length(Edit.Files[0].Spans));
    Transaction := TTyWorkspaceEditTransaction.Create(Store);
    try
      AssertTrue('the planned edit validates against the store',
        Transaction.Validate(Edit, Reason));
      AssertTrue('the planned edit commits', Transaction.Commit(Edit,
        Reason));
    finally
      Transaction.Free;
    end;
    AfterText := Store.Documents[0].Text;
    DeclPos := Pos('procedure M19ButtonClick(Sender: TObject);',
      AfterText);
    BodyPos := Pos('procedure TM19Form.M19ButtonClick(Sender: TObject);',
      AfterText);
    ClassEndPos := Pos('end;', AfterText);
    FinalEndPos := Length(AfterText) - Length('end.' + #13#10);
    AssertTrue('the declaration lands in the unit', DeclPos > 0);
    AssertTrue('the body lands in the unit', BodyPos > 0);
    AssertTrue('the declaration precedes the class close',
      DeclPos < ClassEndPos);
    AssertTrue('the body follows the class close', BodyPos > ClassEndPos);
    AssertTrue('the body precedes the final end', BodyPos < FinalEndPos);
  finally
    Store.Free;
  end;
end;

procedure TDesignerEventPlannerTests.DuplicateHandlerGainsDigit;
var
  TakenText: string;
begin
  AssertEquals('a taken handler name gains a digit', 'M19ButtonClick2',
    TTyDesignerEventPlanner.ProposeHandlerName('M19Button', 'OnClick',
      FullPasUnit));
  TakenText := FullPasUnit + #13#10 + 'M19ButtonClick2' + #13#10;
  AssertEquals('a twice taken handler name keeps counting',
    'M19ButtonClick3', TTyDesignerEventPlanner.ProposeHandlerName(
      'M19Button', 'OnClick', TakenText));
end;

procedure TDesignerEventPlannerTests.MissingClassAnchorRefuses;
var
  Edit: TTyWorkspaceEdit;
  Reason: string;
begin
  AssertFalse('a unit without a class block refuses',
    TTyDesignerEventPlanner.BuildPasFileEdit('m19.pas', NoClassPasUnit,
      'M19Button', 'OnClick', 'M19ButtonClick', 0, Edit, Reason));
  AssertTrue('the refusal names the class-block anchor',
    Pos('class-block', Reason) > 0);
  AssertFalse('a unit without a final end refuses',
    TTyDesignerEventPlanner.BuildPasFileEdit('m19.pas', NoFinalPasUnit,
      'M19Button', 'OnClick', 'M19ButtonClick', 0, Edit, Reason));
  AssertTrue('the refusal names the final-end anchor',
    Pos('final-end', Reason) > 0);
  AssertFalse('an invalid handler name refuses',
    TTyDesignerEventPlanner.BuildPasFileEdit('m19.pas', FreshPasUnit,
      'M19Button', 'OnClick', '9Bad', 0, Edit, Reason));
  AssertTrue('the refusal names the handler', Pos('9Bad', Reason) > 0);
end;

procedure TDesignerEventPlannerTests.
  CandidatesListClickMethodButNotPlainProcedures;
var
  Candidates: TStringList;
begin
  Candidates := TTyDesignerEventPlanner.CandidateHandlers(FullPasUnit);
  try
    AssertEquals('only the click method qualifies', 1, Candidates.Count);
    AssertEquals('the candidate drops the class prefix', 'M19ButtonClick',
      Candidates[0]);
  finally
    Candidates.Free;
  end;
end;

procedure TDesignerEventPlannerTests.RenameSwapsDeclarationLine;
var
  AfterText: UnicodeString;
  Edit: TTyWorkspaceEdit;
  Reason: string;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
  UnitText: string;
begin
  WriteTestFile(FilePath('m19.pas'), RawByteString(FreshPasUnit));
  Store := TTyDocumentStore.Create;
  try
    Store.Open(FilePath('m19.pas'));
    UnitText := string(Store.Documents[0].Text);
    AssertTrue('a lone declaration builds its rename edit',
      TTyDesignerEventPlanner.BuildRenamePasEdit(FilePath('m19.pas'),
        UnitText, 'M19Button', 'M19GoButton',
        Store.Documents[0].Version, Edit, Reason));
    AssertEquals('the rename touches one file', 1, Length(Edit.Files));
    AssertEquals('the rename swaps one span', 1,
      Length(Edit.Files[0].Spans));
    Transaction := TTyWorkspaceEditTransaction.Create(Store);
    try
      AssertTrue('the rename edit validates against the store',
        Transaction.Validate(Edit, Reason));
      AssertTrue('the rename edit commits', Transaction.Commit(Edit,
        Reason));
    finally
      Transaction.Free;
    end;
    AfterText := Store.Documents[0].Text;
    AssertTrue('the committed text carries the new name',
      Pos('M19GoButton: TATButton;', AfterText) > 0);
    AssertTrue('the committed text drops the old name',
      Pos('M19Button', AfterText) = 0);
  finally
    Store.Free;
  end;
end;

procedure TDesignerEventPlannerTests.ReferencedNameRefusesNamingBlocker;
var
  BlockerLine: Integer;
  Edit: TTyWorkspaceEdit;
  Reason: string;
begin
  BlockerLine := LineOf(ReferencedPasUnit, 'M19Button.Caption');
  AssertTrue('the fixture really references the button', BlockerLine > 0);
  AssertFalse('a referenced name refuses its rename edit',
    TTyDesignerEventPlanner.BuildRenamePasEdit('m19.pas',
      ReferencedPasUnit, 'M19Button', 'M19GoButton', 0, Edit, Reason));
  AssertTrue('the refusal points at the blocking line',
    Pos(IntToStr(BlockerLine), Reason) > 0);
  AssertTrue('the refusal shows the blocking reference',
    Pos('Caption', Reason) > 0);
end;

initialization
  RegisterTest(TDesignerEventPlannerTests);

end.
