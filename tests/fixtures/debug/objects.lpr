program objects;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, shapes;

type
  TTitle = type string;

  {$M+}
  TSquare = class(TShape)
  private
    FCount: Integer;
    FEdge: Integer;
  protected
    function GetArea: Integer; override;
  public
    property Hidden: Integer read FCount write FCount;
  published
    property Edge: Integer read FEdge write FEdge;
  end;
  {$M-}

var
  Whole: TSquare;

function TSquare.GetArea: Integer;
begin
  Result := FEdge * FEdge;
end;

procedure Look(Sender: TObject; AShape: TShape);
var
  Any: Variant;
  Bag: TNumbers;
  Below: SmallInt;
  Broad: UnicodeString;
  Empty: TStringList;
  Found: PPlace;
  Grid: TGrid;
  Labelled: ILabelled;
  Line: string;
  Long: string;
  Loose: Pointer;
  Many: array of Integer;
  Place: TPlace;
  Raw: PChar;
  Shapes: array[0..1] of TShape;
  Short: string[20];
  Tale: WideString;
  Title: TTitle;
  Turn: Integer;
begin
  Any := 12;
  Bag := TNumbers.Create;
  Bag.FThing := 21;
  Below := -2;
  Empty := nil;
  Place.X := 7;
  Place.Y := 8;
  Found := @Place;
  Grid[1, 2] := 5;
  Labelled := AShape;
  Line := 'a line';
  Long := StringOfChar('x', 300);
  Loose := AShape;
  SetLength(Many, 250);
  Many[249] := 9;
  Shapes[0] := AShape;
  Shapes[1] := nil;
  Short := 'short';
  Broad := 'broad';
  Raw := PChar(Line);
  Tale := 'tale';
  Title := 'title';
  Turn := 1;
  Turn := Turn + Integer(Any) + Length(Many) + Grid[1, 2] + Found^.X +
    Length(Line) + Length(Short) + Ord(Loose = nil) + Ord(Empty = nil) +
    Length(Labelled.Text) + Ord(Shapes[0] = Sender);
  AShape.Count := Turn;
  WriteLn('looked ', AShape.Area, ' ', AShape.Caption, ' ', AShape.Items[2],
    ' ', AShape.Fifth, ' ', AShape.Half:0:1, ' ', AShape.Veiled, ' ',
    AShape.Scaled(2), ' ', Turn);
  if Turn < 0 then
    WriteLn(AShape.Bad, AShape.Stuck, AShape.Wide, Broad, Raw, Tale, Title,
      Long, AShape.Partner.Sixth, AShape.Spot.X, Below);
  Bag.Free;
end;

procedure Trip(AShape: TShape);
begin
  try
    raise EConvertError.Create('tripped');
  except
    AShape.Count := 6;
  end;
end;

begin
  Whole := TSquare.Create('whole');
  Whole.Edge := 4;
  Whole.Hidden := 77;
  Look(Whole, Whole);
  if ParamStr(1) = 'trip' then
    Trip(Whole);
  WriteLn('done');
end.
