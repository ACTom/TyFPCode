unit test_designlayout;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, fpcunit, testregistry, tyfpcode.design.details,
  tyfpcode.design.layout;

type
  TDesignLayoutTests = class(TTestCase)
  private
    FPlaces: TTyDesignPlaces;
    function Arranged(ACommand: TTyLayoutCommand): string;
    function Shown(const APlaces: TTyDesignPlaces): string;
    function Snap(AGrid: Integer; AUseGrid, AUseGuides: Boolean): TTySnap;
    procedure Add(ALeft, ATop, AWidth, AHeight: Integer);
  protected
    procedure SetUp; override;
  published
    procedure AligningFollowsTheFirst;
    procedure SizesFollowTheFirst;
    procedure SpacingLeavesTheOuterOnesWhereTheyAre;
    procedure SpacingNeedsThree;
    procedure CenteringMovesTheGroupAsOne;
    procedure MirroringTurnsTheGroupRound;
    procedure TheGridTakesPlacesAndSizes;
    procedure ScalingTakesEverything;
    procedure AMoveSnapsToTheGrid;
    procedure AMoveIsPulledToTheEdgeOfANeighbour;
    procedure GuidesWinOverTheGrid;
    procedure ASizeMovesOnlyItsSides;
    procedure ASizeNeverTurnsInsideOut;
    procedure EveryCommandHasAText;
  end;

implementation

procedure TDesignLayoutTests.SetUp;
begin
  inherited SetUp;
  FPlaces := nil;
  Add(10, 10, 50, 20);
  Add(100, 43, 30, 30);
  Add(21, 100, 70, 10);
end;

procedure TDesignLayoutTests.Add(ALeft, ATop, AWidth, AHeight: Integer);
begin
  SetLength(FPlaces, Length(FPlaces) + 1);
  FPlaces[High(FPlaces)].Name := 'C' + IntToStr(Length(FPlaces));
  FPlaces[High(FPlaces)].Left := ALeft;
  FPlaces[High(FPlaces)].Top := ATop;
  FPlaces[High(FPlaces)].Width := AWidth;
  FPlaces[High(FPlaces)].Height := AHeight;
end;

function TDesignLayoutTests.Shown(const APlaces: TTyDesignPlaces): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(APlaces) do
    Result := Result + Format('%d,%d,%d,%d ', [APlaces[Index].Left,
      APlaces[Index].Top, APlaces[Index].Width, APlaces[Index].Height]);
  Result := Trim(Result);
end;

function TDesignLayoutTests.Arranged(ACommand: TTyLayoutCommand): string;
begin
  Result := Shown(ArrangePlaces(FPlaces, ACommand, 400, 300, 8));
end;

function TDesignLayoutTests.Snap(AGrid: Integer; AUseGrid,
  AUseGuides: Boolean): TTySnap;
begin
  Result := Default(TTySnap);
  Result.Grid := AGrid;
  Result.UseGrid := AUseGrid;
  Result.UseGuides := AUseGuides;
end;

procedure TDesignLayoutTests.AligningFollowsTheFirst;
begin
  AssertEquals('left sides', '10,10,50,20 10,43,30,30 10,100,70,10',
    Arranged(tlcLefts));
  AssertEquals('right sides', '10,10,50,20 30,43,30,30 -10,100,70,10',
    Arranged(tlcRights));
  AssertEquals('centers', '10,10,50,20 20,43,30,30 0,100,70,10',
    Arranged(tlcCenters));
  AssertEquals('tops', '10,10,50,20 100,10,30,30 21,10,70,10',
    Arranged(tlcTops));
  AssertEquals('bottoms', '10,10,50,20 100,0,30,30 21,20,70,10',
    Arranged(tlcBottoms));
  AssertEquals('middles', '10,10,50,20 100,5,30,30 21,15,70,10',
    Arranged(tlcMiddles));
  AssertEquals('the given places stay as they were',
    '10,10,50,20 100,43,30,30 21,100,70,10', Shown(FPlaces));
end;

procedure TDesignLayoutTests.SizesFollowTheFirst;
begin
  AssertEquals('width', '10,10,50,20 100,43,50,30 21,100,50,10',
    Arranged(tlcSameWidth));
  AssertEquals('height', '10,10,50,20 100,43,30,20 21,100,70,20',
    Arranged(tlcSameHeight));
  AssertEquals('both', '10,10,50,20 100,43,50,20 21,100,50,20',
    Arranged(tlcSameSize));
end;

procedure TDesignLayoutTests.SpacingLeavesTheOuterOnesWhereTheyAre;
begin
  FPlaces := nil;
  Add(100, 0, 20, 10);
  Add(0, 0, 20, 10);
  Add(30, 0, 40, 10);
  AssertEquals('the middle one goes to the middle',
    '100,0,20,10 0,0,20,10 40,0,40,10', Arranged(tlcSpaceAcross));
  FPlaces := nil;
  Add(0, 0, 10, 20);
  Add(0, 25, 10, 20);
  Add(0, 80, 10, 20);
  AssertEquals('and the same downwards', '0,0,10,20 0,40,10,20 0,80,10,20',
    Arranged(tlcSpaceDown));
end;

procedure TDesignLayoutTests.SpacingNeedsThree;
begin
  FPlaces := nil;
  Add(0, 0, 20, 10);
  Add(50, 0, 20, 10);
  AssertEquals('two stay', Shown(FPlaces), Arranged(tlcSpaceAcross));
end;

procedure TDesignLayoutTests.CenteringMovesTheGroupAsOne;
begin
  AssertEquals('across', '140,10,50,20 230,43,30,30 151,100,70,10',
    Arranged(tlcCenterAcross));
  AssertEquals('down', '10,100,50,20 100,133,30,30 21,190,70,10',
    Arranged(tlcCenterDown));
end;

procedure TDesignLayoutTests.MirroringTurnsTheGroupRound;
begin
  AssertEquals('across', '80,10,50,20 10,43,30,30 49,100,70,10',
    Arranged(tlcMirrorAcross));
  AssertEquals('down', '10,90,50,20 100,47,30,30 21,10,70,10',
    Arranged(tlcMirrorDown));
end;

procedure TDesignLayoutTests.TheGridTakesPlacesAndSizes;
begin
  AssertEquals('places', '8,8,50,20 104,40,30,30 24,104,70,10',
    Arranged(tlcToGrid));
  AssertEquals('sizes', '10,10,48,24 100,43,32,32 21,100,72,8',
    Arranged(tlcSizeToGrid));
end;

procedure TDesignLayoutTests.ScalingTakesEverything;
begin
  AssertEquals('twice as large',
    '20,20,100,40 200,86,60,60 42,200,140,20',
    Shown(ScalePlaces(FPlaces, 200)));
end;

procedure TDesignLayoutTests.AMoveSnapsToTheGrid;
var
  Guides: TTyGuides;
  Moved: TPoint;
begin
  Moved := SnapMove(Rect(10, 10, 60, 30), Point(5, 0),
    Snap(8, True, False), Guides);
  AssertEquals('to the next line', 6, Moved.X);
  AssertEquals('only where it moves', 0, Moved.Y);
  AssertEquals('without guides', 0, Length(Guides));
  Moved := SnapMove(Rect(10, 10, 60, 30), Point(5, 3),
    Snap(8, False, False), Guides);
  AssertEquals('freely without a grid', 5, Moved.X);
end;

procedure TDesignLayoutTests.AMoveIsPulledToTheEdgeOfANeighbour;
var
  Guides: TTyGuides;
  Moved: TPoint;
  Rules: TTySnap;
begin
  Rules := Snap(8, False, True);
  Rules.Others := [Rect(100, 100, 150, 120)];
  Moved := SnapMove(Rect(10, 10, 60, 30), Point(87, 40), Rules, Guides);
  AssertEquals('to its left side', 90, Moved.X);
  AssertTrue('and a line shows it', Length(Guides) > 0);
  AssertTrue('a vertical one', Guides[0].Vertical);
  AssertEquals('at the side', 100, Guides[0].Position);
  AssertEquals('reaching from the moved one', 50, Guides[0].FromPlace);
  AssertEquals('to the neighbour', 120, Guides[0].ToPlace);
end;

procedure TDesignLayoutTests.GuidesWinOverTheGrid;
var
  Guides: TTyGuides;
  Moved: TPoint;
  Rules: TTySnap;
begin
  Rules := Snap(8, True, True);
  Rules.Others := [Rect(101, 200, 170, 220)];
  Moved := SnapMove(Rect(10, 10, 60, 30), Point(90, 0), Rules, Guides);
  AssertEquals('the neighbour is off the grid', 91, Moved.X);
end;

procedure TDesignLayoutTests.ASizeMovesOnlyItsSides;
var
  Guides: TTyGuides;
  Sized: TRect;
begin
  Sized := SnapSize(Rect(16, 16, 60, 40), [tsRight, tsBottom],
    Point(9, 9), Snap(8, True, False), Guides);
  AssertEquals('the left side stays', 16, Sized.Left);
  AssertEquals('the right one snaps', 72, Sized.Right);
  AssertEquals('and so does the bottom', 48, Sized.Bottom);
  Sized := SnapSize(Rect(16, 16, 60, 40), [tsLeft], Point(-9, 9),
    Snap(8, True, False), Guides);
  AssertEquals('a left handle moves the left side', 8, Sized.Left);
  AssertEquals('and nothing else', 40, Sized.Bottom);
end;

procedure TDesignLayoutTests.ASizeNeverTurnsInsideOut;
var
  Guides: TTyGuides;
  Sized: TRect;
begin
  Sized := SnapSize(Rect(16, 16, 60, 40), [tsRight], Point(-200, 0),
    Snap(8, True, False), Guides);
  AssertTrue('some width is left', Sized.Right > Sized.Left);
  AssertEquals('at the side that stays', 16, Sized.Left);
end;

procedure TDesignLayoutTests.EveryCommandHasAText;
var
  Command: TTyLayoutCommand;
  Known: TStringList;
begin
  Known := TStringList.Create;
  try
    for Command := Low(TTyLayoutCommand) to High(TTyLayoutCommand) do
    begin
      AssertTrue('a text', LayoutCommandText(Command) <> '');
      AssertEquals('of its own', -1, Known.IndexOf(
        LayoutCommandText(Command)));
      Known.Add(LayoutCommandText(Command));
    end;
  finally
    Known.Free;
  end;
end;

initialization
  RegisterTest(TDesignLayoutTests);
end.
