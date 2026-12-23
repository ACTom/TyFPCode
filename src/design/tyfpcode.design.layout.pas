unit tyfpcode.design.layout;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, tyfpcode.design.details;

type
  TTyLayoutCommand = (tlcLefts, tlcCenters, tlcRights, tlcTops, tlcMiddles,
    tlcBottoms, tlcSpaceAcross, tlcSpaceDown, tlcCenterAcross, tlcCenterDown,
    tlcSameWidth, tlcSameHeight, tlcSameSize, tlcToGrid, tlcSizeToGrid,
    tlcMirrorAcross, tlcMirrorDown);

  TTyGuide = record
    Vertical: Boolean;
    Position: Integer;
    FromPlace: Integer;
    ToPlace: Integer;
  end;

  TTyGuides = array of TTyGuide;
  TTyRects = array of TRect;

  TTySides = set of (tsLeft, tsTop, tsRight, tsBottom);

  TTySnap = record
    Grid: Integer;
    UseGrid: Boolean;
    UseGuides: Boolean;
    Origin: TPoint;
    Others: TTyRects;
  end;

function ArrangePlaces(const APlaces: TTyDesignPlaces;
  ACommand: TTyLayoutCommand; AParentWidth, AParentHeight,
  AGrid: Integer): TTyDesignPlaces;
function ScalePlaces(const APlaces: TTyDesignPlaces;
  APercent: Integer): TTyDesignPlaces;
function SnapMove(const ABounds: TRect; ADelta: TPoint; const ASnap: TTySnap;
  out AGuides: TTyGuides): TPoint;
function SnapSize(const ABounds: TRect; ASides: TTySides; ADelta: TPoint;
  const ASnap: TTySnap; out AGuides: TTyGuides): TRect;
function LayoutCommandText(ACommand: TTyLayoutCommand): string;

implementation

const
  GuideReach = 4;

resourcestring
  LayoutLefts = 'Align Left Sides';
  LayoutCenters = 'Align Horizontal Centers';
  LayoutRights = 'Align Right Sides';
  LayoutTops = 'Align Tops';
  LayoutMiddles = 'Align Vertical Centers';
  LayoutBottoms = 'Align Bottoms';
  LayoutSpaceAcross = 'Space Equally, Horizontally';
  LayoutSpaceDown = 'Space Equally, Vertically';
  LayoutCenterAcross = 'Center in Parent, Horizontally';
  LayoutCenterDown = 'Center in Parent, Vertically';
  LayoutSameWidth = 'Make Same Width';
  LayoutSameHeight = 'Make Same Height';
  LayoutSameSize = 'Make Same Size';
  LayoutToGrid = 'Align to Grid';
  LayoutSizeToGrid = 'Size to Grid';
  LayoutMirrorAcross = 'Mirror Horizontally';
  LayoutMirrorDown = 'Mirror Vertically';

function LayoutCommandText(ACommand: TTyLayoutCommand): string;
begin
  case ACommand of
    tlcLefts: Result := LayoutLefts;
    tlcCenters: Result := LayoutCenters;
    tlcRights: Result := LayoutRights;
    tlcTops: Result := LayoutTops;
    tlcMiddles: Result := LayoutMiddles;
    tlcBottoms: Result := LayoutBottoms;
    tlcSpaceAcross: Result := LayoutSpaceAcross;
    tlcSpaceDown: Result := LayoutSpaceDown;
    tlcCenterAcross: Result := LayoutCenterAcross;
    tlcCenterDown: Result := LayoutCenterDown;
    tlcSameWidth: Result := LayoutSameWidth;
    tlcSameHeight: Result := LayoutSameHeight;
    tlcSameSize: Result := LayoutSameSize;
    tlcToGrid: Result := LayoutToGrid;
    tlcSizeToGrid: Result := LayoutSizeToGrid;
    tlcMirrorAcross: Result := LayoutMirrorAcross;
  else
    Result := LayoutMirrorDown;
  end;
end;

function Nearest(AValue, AGrid: Integer): Integer;
begin
  if AGrid < 2 then
    Exit(AValue);
  if AValue >= 0 then
    Result := (AValue + AGrid div 2) div AGrid * AGrid
  else
    Result := -((-AValue + AGrid div 2) div AGrid * AGrid);
end;

function ArrangePlaces(const APlaces: TTyDesignPlaces;
  ACommand: TTyLayoutCommand; AParentWidth, AParentHeight,
  AGrid: Integer): TTyDesignPlaces;
var
  Arranged: TTyDesignPlaces;
  First: TTyDesignPlace;
  Bottom, Index, Left, Right, Top: Integer;

  procedure Spread(AAcross: Boolean);
  var
    Free_, Index, Last, Place, Position, Total: Integer;
    Order: array of Integer;
    Swap: Integer;

    function Start(AItem: Integer): Integer;
    begin
      if AAcross then
        Result := APlaces[AItem].Left
      else
        Result := APlaces[AItem].Top;
    end;

    function Extent(AItem: Integer): Integer;
    begin
      if AAcross then
        Result := APlaces[AItem].Width
      else
        Result := APlaces[AItem].Height;
    end;

  begin
    if Length(APlaces) < 3 then
      Exit;
    SetLength(Order, Length(APlaces));
    for Index := 0 to High(Order) do
      Order[Index] := Index;
    for Index := 1 to High(Order) do
      for Place := Index downto 1 do
        if Start(Order[Place]) < Start(Order[Place - 1]) then
        begin
          Swap := Order[Place];
          Order[Place] := Order[Place - 1];
          Order[Place - 1] := Swap;
        end;
    Last := Order[High(Order)];
    Total := 0;
    for Index := 0 to High(Order) do
      Inc(Total, Extent(Index));
    Free_ := Start(Last) + Extent(Last) - Start(Order[0]) - Total;
    Position := Start(Order[0]);
    for Index := 0 to High(Order) do
    begin
      Place := Position + Free_ * Index div High(Order);
      if AAcross then
        Arranged[Order[Index]].Left := Place
      else
        Arranged[Order[Index]].Top := Place;
      Inc(Position, Extent(Order[Index]));
    end;
  end;

begin
  Arranged := Copy(APlaces);
  Result := Arranged;
  if Length(APlaces) = 0 then
    Exit;
  First := APlaces[0];
  Left := First.Left;
  Top := First.Top;
  Right := First.Left + First.Width;
  Bottom := First.Top + First.Height;
  for Index := 1 to High(APlaces) do
  begin
    if APlaces[Index].Left < Left then
      Left := APlaces[Index].Left;
    if APlaces[Index].Top < Top then
      Top := APlaces[Index].Top;
    if APlaces[Index].Left + APlaces[Index].Width > Right then
      Right := APlaces[Index].Left + APlaces[Index].Width;
    if APlaces[Index].Top + APlaces[Index].Height > Bottom then
      Bottom := APlaces[Index].Top + APlaces[Index].Height;
  end;
  case ACommand of
    tlcSpaceAcross: Spread(True);
    tlcSpaceDown: Spread(False);
  end;
  for Index := 0 to High(Arranged) do
    case ACommand of
      tlcLefts: Arranged[Index].Left := First.Left;
      tlcCenters: Arranged[Index].Left := First.Left + (First.Width -
        Arranged[Index].Width) div 2;
      tlcRights: Arranged[Index].Left := First.Left + First.Width -
        Arranged[Index].Width;
      tlcTops: Arranged[Index].Top := First.Top;
      tlcMiddles: Arranged[Index].Top := First.Top + (First.Height -
        Arranged[Index].Height) div 2;
      tlcBottoms: Arranged[Index].Top := First.Top + First.Height -
        Arranged[Index].Height;
      tlcCenterAcross: Inc(Arranged[Index].Left, (AParentWidth - Right -
        Left) div 2);
      tlcCenterDown: Inc(Arranged[Index].Top, (AParentHeight - Bottom -
        Top) div 2);
      tlcSameWidth: Arranged[Index].Width := First.Width;
      tlcSameHeight: Arranged[Index].Height := First.Height;
      tlcSameSize:
        begin
          Arranged[Index].Width := First.Width;
          Arranged[Index].Height := First.Height;
        end;
      tlcToGrid:
        begin
          Arranged[Index].Left := Nearest(Arranged[Index].Left, AGrid);
          Arranged[Index].Top := Nearest(Arranged[Index].Top, AGrid);
        end;
      tlcSizeToGrid:
        begin
          Arranged[Index].Width := Nearest(Arranged[Index].Width, AGrid);
          Arranged[Index].Height := Nearest(Arranged[Index].Height, AGrid);
          if Arranged[Index].Width < 1 then
            Arranged[Index].Width := AGrid;
          if Arranged[Index].Height < 1 then
            Arranged[Index].Height := AGrid;
        end;
      tlcMirrorAcross: Arranged[Index].Left := Left + Right -
        Arranged[Index].Left - Arranged[Index].Width;
      tlcMirrorDown: Arranged[Index].Top := Top + Bottom - Arranged[Index].Top -
        Arranged[Index].Height;
    end;
end;

function ScalePlaces(const APlaces: TTyDesignPlaces;
  APercent: Integer): TTyDesignPlaces;
var
  Index: Integer;

  function Scaled(AValue: Integer): Integer;
  begin
    Result := (AValue * APercent + 50) div 100;
  end;

begin
  Result := Copy(APlaces);
  for Index := 0 to High(Result) do
  begin
    Result[Index].Left := Scaled(Result[Index].Left);
    Result[Index].Top := Scaled(Result[Index].Top);
    Result[Index].Width := Scaled(Result[Index].Width);
    Result[Index].Height := Scaled(Result[Index].Height);
  end;
end;

type
  TTyEdges = array of Integer;

function EdgesOf(const ARect: TRect; AAcross, AWithCenter: Boolean): TTyEdges;
begin
  Result := nil;
  if AAcross then
    Result := [ARect.Left, ARect.Right]
  else
    Result := [ARect.Top, ARect.Bottom];
  if AWithCenter then
    Result := Concat(Result, [(Result[0] + Result[1]) div 2]);
end;

function PullToGuide(const AEdges: TTyEdges; const ASnap: TTySnap; AAcross,
  AWithCenter: Boolean; out APull: Integer): Boolean;
var
  Distance, Edge, Index, Other, Theirs: Integer;
  Others: TTyEdges;
begin
  Result := False;
  APull := GuideReach + 1;
  for Index := 0 to High(ASnap.Others) do
  begin
    Others := EdgesOf(ASnap.Others[Index], AAcross, AWithCenter);
    for Edge := 0 to High(AEdges) do
      for Other := 0 to High(Others) do
      begin
        if (Edge = 2) <> (Other = 2) then
          Continue;
        Theirs := Others[Other];
        Distance := Theirs - AEdges[Edge];
        if Abs(Distance) < Abs(APull) then
        begin
          APull := Distance;
          Result := True;
        end;
      end;
  end;
end;

procedure CollectGuides(const ABounds: TRect; const ASnap: TTySnap;
  AAcross, AWithCenter: Boolean; const AWanted: TTyEdges;
  var AGuides: TTyGuides);
var
  Edge, Index, Other, Place: Integer;
  Guide: TTyGuide;
  Known: Boolean;
  Others: TTyEdges;
begin
  for Edge := 0 to High(AWanted) do
    for Index := 0 to High(ASnap.Others) do
    begin
      Others := EdgesOf(ASnap.Others[Index], AAcross, AWithCenter);
      for Other := 0 to High(Others) do
      begin
        if (Others[Other] <> AWanted[Edge]) or
          ((Edge = 2) <> (Other = 2)) then
          Continue;
        Guide.Vertical := AAcross;
        Guide.Position := AWanted[Edge];
        if AAcross then
        begin
          Guide.FromPlace := ABounds.Top;
          Guide.ToPlace := ABounds.Bottom;
          if ASnap.Others[Index].Top < Guide.FromPlace then
            Guide.FromPlace := ASnap.Others[Index].Top;
          if ASnap.Others[Index].Bottom > Guide.ToPlace then
            Guide.ToPlace := ASnap.Others[Index].Bottom;
        end
        else
        begin
          Guide.FromPlace := ABounds.Left;
          Guide.ToPlace := ABounds.Right;
          if ASnap.Others[Index].Left < Guide.FromPlace then
            Guide.FromPlace := ASnap.Others[Index].Left;
          if ASnap.Others[Index].Right > Guide.ToPlace then
            Guide.ToPlace := ASnap.Others[Index].Right;
        end;
        Known := False;
        for Place := 0 to High(AGuides) do
          if (AGuides[Place].Vertical = Guide.Vertical) and
            (AGuides[Place].Position = Guide.Position) then
          begin
            Known := True;
            if Guide.FromPlace < AGuides[Place].FromPlace then
              AGuides[Place].FromPlace := Guide.FromPlace;
            if Guide.ToPlace > AGuides[Place].ToPlace then
              AGuides[Place].ToPlace := Guide.ToPlace;
          end;
        if not Known then
        begin
          SetLength(AGuides, Length(AGuides) + 1);
          AGuides[High(AGuides)] := Guide;
        end;
        Break;
      end;
    end;
end;

function SnapMove(const ABounds: TRect; ADelta: TPoint; const ASnap: TTySnap;
  out AGuides: TTyGuides): TPoint;
var
  Moved: TRect;
  Pull: Integer;
begin
  AGuides := nil;
  Result := ADelta;
  Moved := ABounds;
  OffsetRect(Moved, ADelta.X, ADelta.Y);
  if ASnap.UseGuides and PullToGuide(EdgesOf(Moved, True, True), ASnap, True,
    True, Pull) then
    Inc(Result.X, Pull)
  else if ASnap.UseGrid and (ADelta.X <> 0) then
    Result.X := Nearest(Moved.Left - ASnap.Origin.X, ASnap.Grid) +
      ASnap.Origin.X - ABounds.Left;
  if ASnap.UseGuides and PullToGuide(EdgesOf(Moved, False, True), ASnap,
    False, True, Pull) then
    Inc(Result.Y, Pull)
  else if ASnap.UseGrid and (ADelta.Y <> 0) then
    Result.Y := Nearest(Moved.Top - ASnap.Origin.Y, ASnap.Grid) +
      ASnap.Origin.Y - ABounds.Top;
  if not ASnap.UseGuides then
    Exit;
  Moved := ABounds;
  OffsetRect(Moved, Result.X, Result.Y);
  CollectGuides(Moved, ASnap, True, True, EdgesOf(Moved, True, True),
    AGuides);
  CollectGuides(Moved, ASnap, False, True, EdgesOf(Moved, False, True),
    AGuides);
end;

function SnapSize(const ABounds: TRect; ASides: TTySides; ADelta: TPoint;
  const ASnap: TTySnap; out AGuides: TTyGuides): TRect;

  function Side(AValue, ADistance, AOrigin: Integer;
    AAcross: Boolean): Integer;
  var
    Pull: Integer;
  begin
    Result := AValue + ADistance;
    if ASnap.UseGuides and PullToGuide([Result], ASnap, AAcross, False,
      Pull) then
      Inc(Result, Pull)
    else if ASnap.UseGrid and (ADistance <> 0) then
      Result := Nearest(Result - AOrigin, ASnap.Grid) + AOrigin;
  end;

begin
  AGuides := nil;
  Result := ABounds;
  if tsLeft in ASides then
    Result.Left := Side(ABounds.Left, ADelta.X, ASnap.Origin.X, True);
  if tsRight in ASides then
    Result.Right := Side(ABounds.Right, ADelta.X, ASnap.Origin.X, True);
  if tsTop in ASides then
    Result.Top := Side(ABounds.Top, ADelta.Y, ASnap.Origin.Y, False);
  if tsBottom in ASides then
    Result.Bottom := Side(ABounds.Bottom, ADelta.Y, ASnap.Origin.Y, False);
  if Result.Right <= Result.Left then
    if tsLeft in ASides then
      Result.Left := Result.Right - 1
    else
      Result.Right := Result.Left + 1;
  if Result.Bottom <= Result.Top then
    if tsTop in ASides then
      Result.Top := Result.Bottom - 1
    else
      Result.Bottom := Result.Top + 1;
  if not ASnap.UseGuides then
    Exit;
  if tsLeft in ASides then
    CollectGuides(Result, ASnap, True, False, [Result.Left], AGuides);
  if tsRight in ASides then
    CollectGuides(Result, ASnap, True, False, [Result.Right], AGuides);
  if tsTop in ASides then
    CollectGuides(Result, ASnap, False, False, [Result.Top], AGuides);
  if tsBottom in ASides then
    CollectGuides(Result, ASnap, False, False, [Result.Bottom], AGuides);
end;

end.
