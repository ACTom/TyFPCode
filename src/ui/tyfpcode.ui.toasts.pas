unit tyfpcode.ui.toasts;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.app.presentation;

type
  ITyToastSurface = interface
    procedure ClearChoices;
    procedure AppendChoice(const AText: string);
  end;

  TTyToastView = class
  private
    FSurface: ITyToastSurface;
  public
    constructor Create(const ASurface: ITyToastSurface);
    destructor Destroy; override;
    procedure Render(const ACenter: TTyToastCenter);
  end;

function ToastRowText(const AToast: TTyToast): string;

implementation

function ToastRowText(const AToast: TTyToast): string;
begin
  Result := AToast.Text;
end;

constructor TTyToastView.Create(const ASurface: ITyToastSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyToastView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyToastView.Render(const ACenter: TTyToastCenter);
var
  I: Integer;
  Listed: TTyToasts;
begin
  Listed := ACenter.ListToasts;
  FSurface.ClearChoices;
  for I := 0 to High(Listed) do
    FSurface.AppendChoice(ToastRowText(Listed[I]));
end;

end.
