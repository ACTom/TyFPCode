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
  Broad: UnicodeString;
  Empty: TStringList;
  Found: PPlace;
  Grid: TGrid;
  Labelled: ILabelled;
  Line: string;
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
  Empty := nil;
  Place.X := 7;
  Place.Y := 8;
  Found := @Place;
  Grid[1, 2] := 5;
  Labelled := AShape;
  Line := 'a line';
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
    WriteLn(AShape.Bad, AShape.Stuck, AShape.Wide, Broad, Raw, Tale, Title);
end;

begin
  Whole := TSquare.Create('whole');
  Whole.Edge := 4;
  Whole.Hidden := 77;
  Look(Whole, Whole);
  WriteLn('done');
end.
