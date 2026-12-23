unit tyfpcode.ui.rowink;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, tyControls.Types, tyControls.Painter,
  tyControls.ValueListEditor;

type
  TTyRowInkEvent = procedure(ARow: TTyValueRow; var AName,
    AValue: TColor) of object;

  TTyValueListEditor = class(tyControls.ValueListEditor.TTyValueListEditor)
  private
    FOnRowInk: TTyRowInkEvent;
  protected
    procedure PaintItemContent(P: TTyPainter; const ARowRect: TRect;
      AIndex: Integer; const AStyle: TTyStyleSet); override;
  public
    property OnRowInk: TTyRowInkEvent read FOnRowInk write FOnRowInk;
  end;

implementation

uses
  tyControls.ColorMath;

procedure TTyValueListEditor.PaintItemContent(P: TTyPainter;
  const ARowRect: TRect; AIndex: Integer; const AStyle: TTyStyleSet);
var
  Kept, NameInk, ValueInk: TColor;
  Painted: TTyValueRow;
  Inked: TTyStyleSet;
begin
  Painted := DisplayRow(AIndex);
  if not Assigned(FOnRowInk) or not Assigned(Painted) or
    (AIndex = ItemIndex) then
  begin
    inherited PaintItemContent(P, ARowRect, AIndex, AStyle);
    Exit;
  end;
  NameInk := TyColorToLCL(AStyle.TextColor);
  ValueInk := NameInk;
  FOnRowInk(Painted, NameInk, ValueInk);
  Inked := AStyle;
  Inked.TextColor := TyColorFromLCL(NameInk, 255);
  Kept := Painted.TextColor;
  Painted.TextColor := ValueInk;
  try
    inherited PaintItemContent(P, ARowRect, AIndex, Inked);
  finally
    Painted.TextColor := Kept;
  end;
end;

end.
