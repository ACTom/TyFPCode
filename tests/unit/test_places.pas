unit test_places;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.app.places;

type
  TPlaceHistoryTests = class(TTestCase)
  private
    FHistory: TTyPlaceHistory;
    function Went(ABack: Boolean; ANow: Integer): Integer;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure BackReturnsToWhereTheUserLeft;
    procedure ForwardTakesBackTheWayBack;
    procedure ANewJumpForgetsTheWayForward;
    procedure ThePlaceTheUserIsAtIsPassedOver;
    procedure OnlySoManyPlacesAreKept;
  end;

implementation

procedure TPlaceHistoryTests.SetUp;
begin
  inherited SetUp;
  FHistory := TTyPlaceHistory.Create;
end;

procedure TPlaceHistoryTests.TearDown;
begin
  FreeAndNil(FHistory);
  inherited TearDown;
end;

function TPlaceHistoryTests.Went(ABack: Boolean; ANow: Integer): Integer;
var
  Place: TTyPlace;
begin
  Result := 0;
  if ABack and FHistory.GoBack(PlaceAt('a.pas', ANow, 1), Place) then
    Result := Place.Line;
  if not ABack and FHistory.GoForward(PlaceAt('a.pas', ANow, 1), Place) then
    Result := Place.Line;
end;

procedure TPlaceHistoryTests.BackReturnsToWhereTheUserLeft;
begin
  AssertFalse('nowhere yet', FHistory.CanGoBack(PlaceAt('a.pas', 1, 1)));
  FHistory.Leave(PlaceAt('a.pas', 10, 4));
  FHistory.Leave(PlaceAt('a.pas', 200, 1));
  AssertTrue('there is a way', FHistory.CanGoBack(PlaceAt('b.pas', 1, 1)));
  AssertEquals('the last place first', 200, Went(True, 300));
  AssertEquals('then the one before', 10, Went(True, 200));
  AssertEquals('then none', 0, Went(True, 10));
end;

procedure TPlaceHistoryTests.ForwardTakesBackTheWayBack;
begin
  FHistory.Leave(PlaceAt('a.pas', 10, 1));
  FHistory.Leave(PlaceAt('a.pas', 200, 1));
  AssertEquals('back', 200, Went(True, 300));
  AssertEquals('back again', 10, Went(True, 200));
  AssertTrue(FHistory.CanGoForward(PlaceAt('a.pas', 10, 1)));
  AssertEquals('forward', 200, Went(False, 10));
  AssertEquals('to the end', 300, Went(False, 200));
  AssertEquals('and no further', 0, Went(False, 300));
  AssertEquals('and back once more', 200, Went(True, 300));
end;

procedure TPlaceHistoryTests.ANewJumpForgetsTheWayForward;
begin
  FHistory.Leave(PlaceAt('a.pas', 10, 1));
  AssertEquals('back', 10, Went(True, 200));
  FHistory.Leave(PlaceAt('a.pas', 10, 1));
  AssertFalse('nothing is ahead',
    FHistory.CanGoForward(PlaceAt('a.pas', 50, 1)));
end;

procedure TPlaceHistoryTests.ThePlaceTheUserIsAtIsPassedOver;
begin
  FHistory.Leave(PlaceAt('a.pas', 10, 1));
  FHistory.Leave(PlaceAt('a.pas', 20, 1));
  FHistory.Leave(PlaceAt('a.pas', 20, 9));
  AssertEquals('the same line counts once', 10, Went(True, 20));
  AssertFalse(FHistory.CanGoBack(PlaceAt('a.pas', 10, 1)));
end;

procedure TPlaceHistoryTests.OnlySoManyPlacesAreKept;
var
  Index: Integer;
begin
  for Index := 1 to RememberedPlaces + 5 do
    FHistory.Leave(PlaceAt('a.pas', Index, 1));
  for Index := RememberedPlaces + 5 downto 6 do
    AssertEquals(Index, Went(True, Index + 1));
  AssertEquals('the oldest are gone', 0, Went(True, 6));
end;

initialization
  RegisterTest(TPlaceHistoryTests);

end.
