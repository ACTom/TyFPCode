unit samplegauge;
{$mode objfpc}{$H+}
interface
uses Classes, Controls;
type
  TSampleGauge = class(TGraphicControl)
  private
    FLevel: Integer;
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Align;
    property Level: Integer read FLevel write FLevel default 50;
    property OnClick;
  end;
procedure Register;
implementation
uses Graphics;
constructor TSampleGauge.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FLevel := 50;
  SetInitialBounds(0, 0, 80, 20);
  WriteLn('a component that writes to the console');
end;
procedure TSampleGauge.Paint;
begin
  Canvas.Brush.Color := clLime;
  Canvas.FillRect(0, 0, Width * FLevel div 100, Height);
end;
procedure Register;
begin
  RegisterComponents('Samples', [TSampleGauge]);
end;
end.
