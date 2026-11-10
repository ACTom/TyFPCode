unit test_completion_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.protocol,
  tyfpcode.core.listsurface, tyfpcode.ui.completionview, test_list_support;

type
  TCompletionViewTests = class(TTestCase)
  private
    FSurface: TRecordingListSurface;
    FSurfaceRef: ITyListSurface;
    FView: TTyCompletionView;
    function Item(const AText, ADetail: string): TTyLangItem;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RowsFollowThePrefix;
    procedure KindPicksTheIcon;
    procedure TheFirstRowIsSelected;
    procedure NoMatchRendersNothing;
  end;

implementation

function TCompletionViewTests.Item(const AText, ADetail: string): TTyLangItem;
begin
  Result := Default(TTyLangItem);
  Result.Text := AText;
  Result.Detail := ADetail;
end;

procedure TCompletionViewTests.SetUp;
begin
  FSurface := TRecordingListSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyCompletionView.Create(FSurfaceRef);
end;

procedure TCompletionViewTests.TearDown;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
end;

procedure TCompletionViewTests.RowsFollowThePrefix;
var
  Items: TTyLangItems;
begin
  Items := nil;
  SetLength(Items, 3);
  Items[0] := Item('Foo', '');
  Items[1] := Item('FooBar', '');
  Items[2] := Item('Bar', '');
  AssertEquals('two items start with the prefix', 2,
    FView.Render(Items, 'fo'));
  AssertEquals('the surface agrees', 2, FSurface.Count);
  AssertEquals('Foo first', 'Foo', FSurface.TextOf(0, 0));
  AssertEquals('FooBar second', 'FooBar', FSurface.TextOf(1, 0));
end;

procedure TCompletionViewTests.KindPicksTheIcon;
var
  Items: TTyLangItems;
begin
  Items := nil;
  SetLength(Items, 2);
  Items[0] := Item('DoThing', 'Procedure');
  Items[1] := Item('DoValue', 'Var');
  FView.Render(Items, 'Do');
  AssertEquals('a procedure', 'square-function', FSurface.IconOf(0));
  AssertEquals('a variable', 'variable', FSurface.IconOf(1));
  AssertEquals('the kind is the second column', 'Procedure',
    FSurface.TextOf(0, 1));
end;

procedure TCompletionViewTests.TheFirstRowIsSelected;
var
  Items: TTyLangItems;
  Text: string;
begin
  Items := nil;
  SetLength(Items, 2);
  Items[0] := Item('Alpha', '');
  Items[1] := Item('Beta', '');
  FView.Render(Items, '');
  AssertEquals('row 0 is selected', 0, FSurface.Selected);
  AssertTrue('the selection has text', FView.TrySelectedText(Text));
  AssertEquals('it is the first item', 'Alpha', Text);
  AssertEquals('one update', 0, FSurface.UpdateDepth);
end;

procedure TCompletionViewTests.NoMatchRendersNothing;
var
  Items: TTyLangItems;
  Text: string;
begin
  Items := nil;
  SetLength(Items, 1);
  Items[0] := Item('Alpha', '');
  AssertEquals('nothing matches', 0, FView.Render(Items, 'zz'));
  AssertEquals('and the surface is empty', 0, FSurface.Count);
  AssertFalse('so nothing is selected', FView.TrySelectedText(Text));
end;

initialization
  RegisterTest(TCompletionViewTests);

end.
