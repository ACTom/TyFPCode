unit test_completion;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.app.completion,
  tyfpcode.lang.protocol;

type
  TCompletionModelTests = class(TTestCase)
  private
    FItems: TTyLangItems;
    FModel: TTyCompletionModel;
    function Names(const ATyped: string): string;
    procedure Offer(const AName, AKind: string; ALevel: Integer = 1;
      AFit: Integer = 1; ATakes: Boolean = False);
    procedure Take(ATruncated: Boolean = False);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure StartsComeBeforeHumpsAndMiddles;
    procedure TheNearestScopeComesFirst;
    procedure WhatFitsComesFirst;
    procedure AWholeWordComesFirst;
    procedure WhatWasChosenComesBack;
    procedure KeywordsAreThereAtOnce;
    procedure NearNamesAreThereAtOnce;
    procedure NearNamesComeBeforeAllOthers;
    procedure MembersHaveNoKeywords;
    procedure NothingTypedShowsNoKeywords;
    procedure OverloadsAreOneRow;
    procedure ANameIsNotListedTwice;
    procedure TheListIsCut;
    procedure ARoutineGetsItsBrackets;
    procedure BracketsAreLeftOutWhereTheyAreWrong;
    procedure TheListOpensAfterLettersAndDots;
    procedure TheListStaysClosedWhereANameIsMade;
    procedure PlacesAreTold;
  end;

implementation

procedure TCompletionModelTests.SetUp;
begin
  inherited SetUp;
  FModel := TTyCompletionModel.Create;
  FModel.Open(False);
  FItems := nil;
end;

procedure TCompletionModelTests.TearDown;
begin
  FreeAndNil(FModel);
  inherited TearDown;
end;

procedure TCompletionModelTests.Offer(const AName, AKind: string; ALevel,
  AFit: Integer; ATakes: Boolean);
var
  Item: TTyLangItem;
begin
  Item := Default(TTyLangItem);
  Item.Text := AName;
  Item.Detail := AKind;
  Item.Depth := ALevel;
  Item.Fit := AFit;
  Item.TakesParameters := ATakes;
  FItems := Concat(FItems, [Item]);
end;

procedure TCompletionModelTests.Take(ATruncated: Boolean);
begin
  FModel.TakeAnswer(FItems, ATruncated);
end;

function TCompletionModelTests.Names(const ATyped: string): string;
var
  Choice: TTyChoice;
begin
  FModel.Narrow(ATyped);
  Result := '';
  for Choice in FModel.Shown do
    Result := Result + Choice.Text + ' ';
  Result := Trim(Result);
end;

procedure TCompletionModelTests.StartsComeBeforeHumpsAndMiddles;
begin
  Offer('Unfiled', 'Var');
  Offer('GetFileName', 'Procedure');
  Offer('FileName', 'Var');
  Offer('Other', 'Var');
  Take;
  AssertEquals('FileName GetFileName Unfiled', Names('file'));
end;

procedure TCompletionModelTests.TheNearestScopeComesFirst;
begin
  Offer('Alpha', 'Var', 9);
  Offer('Apple', 'Var', 0);
  Offer('Anchor', 'Var', 1);
  Take;
  AssertEquals('Apple Anchor Alpha', Names(''));
end;

procedure TCompletionModelTests.WhatFitsComesFirst;
begin
  Offer('Alpha', 'Var', 0, 1);
  Offer('Apple', 'Var', 5, 3);
  Take;
  AssertEquals('Apple Alpha', Names('a'));
end;

procedure TCompletionModelTests.AWholeWordComesFirst;
begin
  Offer('Names', 'Var', 0);
  Offer('Name', 'Var', 5);
  Take;
  AssertEquals('Name Names', Names('name'));
end;

procedure TCompletionModelTests.WhatWasChosenComesBack;
begin
  Offer('Alpha', 'Var');
  Offer('Apple', 'Var');
  Offer('Anchor', 'Var');
  Take;
  AssertEquals('Alpha Anchor Apple', Names('a'));
  FModel.NoteChosen('Apple');
  FModel.NoteChosen('Anchor');
  AssertEquals('the last one first', 'Anchor Apple Alpha', Names('a'));
end;

procedure TCompletionModelTests.KeywordsAreThereAtOnce;
begin
  FModel.OfferKeywords;
  AssertEquals('while', Names('whi'));
  Offer('WhiteSpace', 'Var');
  Take;
  AssertEquals('the answer joins them', 'while WhiteSpace', Names('whi'));
end;

procedure TCompletionModelTests.NearNamesAreThereAtOnce;
begin
  FModel.OfferKeywords;
  FModel.OfferNear('sum', 'sum: Integer', 'Var', nnLocal);
  FModel.OfferNear('SubTotal', '', 'Procedure', nnMember);
  AssertEquals('before any answer', 'sum SubTotal set shl shr specialize ' +
    'string', Names('s'));
  AssertEquals('and before a letter', 'sum SubTotal', Names(''));
  Offer('Succ', 'Procedure', 9);
  Offer('SUM', 'Var', 0);
  Take;
  AssertEquals('an answer does not list them twice', 'SUM SubTotal set ' +
    'shl shr specialize string Succ', Names('s'));
end;

procedure TCompletionModelTests.NearNamesComeBeforeAllOthers;
begin
  FModel.OfferKeywords;
  FModel.OfferNear('Unit_', '', 'Const', nnUnit);
  FModel.OfferNear('Until_', '', 'Var', nnLocal);
  FModel.OfferNear('Union', '', 'Var', nnMember);
  Offer('UnlockAll', 'Procedure', 2, 3);
  Take;
  AssertEquals('the nearest first, then keywords, then what others ' +
    'declare, however well it fits', 'Until_ Union Unit_ unit until ' +
    'UnlockAll', Names('un'));
  AssertEquals('a whole word stays first', 'until', Copy(Names('until'), 1,
    5));
end;

procedure TCompletionModelTests.MembersHaveNoKeywords;
begin
  FModel.Open(True);
  FModel.OfferKeywords;
  FModel.OfferSnippet('whileb', 'while with begin');
  AssertEquals('', Names('whi'));
end;

procedure TCompletionModelTests.NothingTypedShowsNoKeywords;
begin
  FModel.OfferKeywords;
  Offer('Self', 'Var');
  Take;
  AssertEquals('Self', Names(''));
end;

procedure TCompletionModelTests.OverloadsAreOneRow;
begin
  Offer('Add', 'Procedure', 1, 1, True);
  Offer('Add', 'Procedure', 1, 1, True);
  Offer('Add', 'Procedure', 1, 1, True);
  Take;
  AssertEquals('Add', Names('add'));
  AssertEquals(2, FModel.Shown[0].Overloads);
end;

procedure TCompletionModelTests.ANameIsNotListedTwice;
begin
  FModel.OfferKeywords;
  FModel.OfferWord('Break');
  FModel.OfferWord('Brown');
  Offer('Break', 'Procedure');
  Take;
  AssertEquals('Break Brown', Names('br'));
  AssertEquals('the answer knows more than a word', 'Procedure',
    FModel.Shown[0].Kind);
end;

procedure TCompletionModelTests.TheListIsCut;
var
  Index: Integer;
begin
  for Index := 1 to FurthestChoices + 50 do
    Offer('Name' + IntToStr(Index), 'Var');
  Take(True);
  AssertEquals(FurthestChoices, FModel.Narrow('name'));
  AssertTrue('and there may be more', FModel.Truncated);
end;

function Routine(ATakes: Boolean): TTyChoice;
begin
  Result := Default(TTyChoice);
  Result.Text := 'Add';
  Result.TakesParameters := ATakes;
end;

procedure TCompletionModelTests.ARoutineGetsItsBrackets;
var
  Insertion: TTyInsertion;
begin
  Insertion := InsertionOf(Routine(True), '  List.a', ';', True);
  AssertEquals('Add()', Insertion.Text);
  AssertEquals('the caret stands between them', 1, Insertion.CaretBack);
  AssertTrue(Insertion.OpensParameters);
  AssertEquals('one without parameters has none', 'Add',
    InsertionOf(Routine(False), '  List.a', ';', True).Text);
  AssertEquals('nor when they are not wanted', 'Add',
    InsertionOf(Routine(True), '  List.a', ';', False).Text);
end;

procedure TCompletionModelTests.BracketsAreLeftOutWhereTheyAreWrong;
begin
  AssertEquals('there are some', 'Add', InsertionOf(Routine(True), '  a',
    ' (1)', True).Text);
  AssertEquals('an address', 'Add', InsertionOf(Routine(True),
    '  OnClick := @a', ';', True).Text);
  AssertEquals('a heading', 'Add', InsertionOf(Routine(True),
    'procedure TForm1.a', ';', True).Text);
  AssertEquals('a heading of the class', 'Add', InsertionOf(Routine(True),
    'class function TForm1.a', ';', True).Text);
end;

procedure TCompletionModelTests.TheListOpensAfterLettersAndDots;
begin
  AssertTrue(OpensByItself('  x', 1));
  AssertFalse('too few letters', OpensByItself('  x', 2));
  AssertTrue(OpensByItself('  xy', 2));
  AssertTrue(OpensByItself('  List.', 2));
  AssertTrue(OpensByItself('  Items[0].', 2));
  AssertTrue(OpensByItself('  Next^.', 2));
  AssertFalse('a range', OpensByItself('  0..', 1));
  AssertFalse('a number', OpensByItself('  3.', 1));
  AssertFalse('a number again', OpensByItself('  12', 1));
  AssertFalse('a hexadecimal number', OpensByItself('  $a', 1));
  AssertFalse(OpensByItself('  ', 1));
end;

procedure TCompletionModelTests.TheListStaysClosedWhereANameIsMade;
begin
  AssertFalse(OpensByItself('procedure Fo', 1));
  AssertFalse(OpensByItself('  var In', 1));
  AssertTrue('after its class', OpensByItself('procedure TForm1.', 1));
  AssertTrue('its type', OpensByItself('  var Index: In', 1));
  AssertTrue(OpensByItself('  variable', 1));
end;

procedure TCompletionModelTests.PlacesAreTold;
begin
  AssertTrue(IsMemberAccess('  List.ad'));
  AssertTrue(IsMemberAccess('  List.'));
  AssertFalse(IsMemberAccess('  List'));
  AssertTrue(InUsesClause('uses Classes, Sys'));
  AssertFalse(InUsesClause('uses Classes; Sys'));
  AssertTrue('on lines of its own', InUsesClause('interface'#10#10'uses'#10 +
    '  Classes, { no ; here } SysUtils, // nor ; here'#10'  Fo'));
  AssertFalse('after it', InUsesClause('uses'#10'  Classes;'#10#10'type'#10 +
    '  T'));
  AssertFalse('a word like it', InUsesClause('  MyUses, Fo'));
  AssertEquals('ad', TypedWord('  List.ad'));
end;

initialization
  RegisterTest(TCompletionModelTests);

end.
