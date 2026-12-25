unit shapes;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TShade = (shLight, shDark, shBlack);
  TShades = set of TShade;

  TPlace = record
    X, Y: Integer;
  end;
  PPlace = ^TPlace;

  TGrid = array[0..1, 0..2] of Integer;

  ILabelled = interface
    ['{5B0C7E0E-2F6B-4C1D-9C8E-6B1B2A7C9D10}']
    function Text: string;
  end;

  {$M+}
  TShape = class(TInterfacedObject, ILabelled)
  private
    FCount: Integer;
    FName: string;
    FNext: TShape;
    FOnMove: TNotifyEvent;
    FPlace: TPlace;
    FShade: TShade;
    FShades: TShades;
    function GetBad: Integer;
    function GetCaption: string;
    function GetHalf: Double;
    function GetIndexed(AIndex: Integer): Integer;
    function GetItem(AIndex: Integer): Integer;
    function GetNext: TShape;
    function GetPartner: TShape;
    function GetStuck: Integer;
    function GetVeiled: Boolean;
    function GetWide: UnicodeString;
  protected
    function GetArea: Integer; virtual;
  public
    Notes: TStringList;
    constructor Create(const AName: string);
    destructor Destroy; override;
    procedure Move(Sender: TObject);
    function Text: string;
    function Scaled(AFactor: Integer): Integer;
    property Area: Integer read GetArea;
    property Bad: Integer read GetBad;
    property Items[AIndex: Integer]: Integer read GetItem;
    property Name: string read FName write FName;
    property Partner: TShape read GetPartner;
    property Sixth: Integer index 6 read GetIndexed;
    property Spot: TPlace read FPlace;
    property Stuck: Integer read GetStuck;
  published
    property Caption: string read GetCaption;
    property Count: Integer read FCount write FCount;
    property Fifth: Integer index 5 read GetIndexed;
    property Half: Double read GetHalf;
    property Next: TShape read GetNext;
    property OnMove: TNotifyEvent read FOnMove write FOnMove;
    property Shade: TShade read FShade write FShade;
    property Shades: TShades read FShades write FShades;
    property Veiled: Boolean read GetVeiled;
    property Wide: UnicodeString read GetWide;
  end;
  {$M-}

  generic TBag<T> = class
  public
    FSize: Integer;
    FThing: T;
  end;

  TNumbers = specialize TBag<Integer>;

implementation

constructor TShape.Create(const AName: string);
begin
  inherited Create;
  _AddRef;
  FName := AName;
  FCount := 3;
  FPlace.X := 1;
  FPlace.Y := 2;
  FShade := shDark;
  FShades := [shLight, shBlack];
  FOnMove := @Move;
  Notes := TStringList.Create;
  Notes.Add('first');
end;

destructor TShape.Destroy;
begin
  Notes.Free;
  inherited Destroy;
end;

procedure TShape.Move(Sender: TObject);
begin
  Inc(FPlace.X);
end;

function TShape.Text: string;
begin
  Result := 'shape ' + FName;
end;

function TShape.Scaled(AFactor: Integer): Integer;
begin
  Result := FCount * AFactor;
end;

function TShape.GetArea: Integer;
begin
  Result := 0;
end;

function TShape.GetBad: Integer;
begin
  Result := 0;
  raise EConvertError.Create('no value');
end;

function TShape.GetCaption: string;
begin
  Result := FName + ' ' + IntToStr(FCount);
end;

function TShape.GetHalf: Double;
begin
  Result := FCount / 2;
end;

function TShape.GetIndexed(AIndex: Integer): Integer;
begin
  Result := AIndex * 10;
end;

function TShape.GetItem(AIndex: Integer): Integer;
begin
  Result := AIndex + 100;
end;

function TShape.GetNext: TShape;
begin
  Result := FNext;
end;

function TShape.GetPartner: TShape;
begin
  Result := Self;
end;

function TShape.GetStuck: Integer;
begin
  Result := 0;
  while FCount > 0 do
    Result := Result xor 1;
end;

function TShape.GetVeiled: Boolean;
begin
  Result := True;
end;

function TShape.GetWide: UnicodeString;
begin
  Result := UnicodeString(FName) + ' wide';
end;

end.
