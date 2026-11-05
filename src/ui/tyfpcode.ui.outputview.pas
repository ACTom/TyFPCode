unit tyfpcode.ui.outputview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.build.outputsurface;

function MakeOutputView(AMemo: TTyMemo): TTyOutputView;
function MakeOutputSurface(AMemo: TTyMemo): ITyOutputSurface;

implementation

type
  TTyMemoAccess = class(TTyMemo);

  TTyMemoOutputSurface = class(TInterfacedObject, ITyOutputSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    function IsScrolledToEnd: Boolean;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    procedure RemoveRows(AIndex, ACount: Integer);
    procedure ReplaceRow(AIndex: Integer; const AText: string);
    procedure ScrollToEnd;
  end;

constructor TTyMemoOutputSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create('Output memo must be assigned');
  FMemo := AMemo;
end;

function TTyMemoOutputSurface.IsScrolledToEnd: Boolean;
begin
  Result := TTyMemoAccess(FMemo).TopRow >= TTyMemoAccess(FMemo).MaxTopLine;
end;

procedure TTyMemoOutputSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoOutputSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoOutputSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoOutputSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

procedure TTyMemoOutputSurface.RemoveRows(AIndex, ACount: Integer);
var
  I: Integer;
begin
  for I := 1 to ACount do
    FMemo.Lines.Delete(AIndex);
end;

procedure TTyMemoOutputSurface.ReplaceRow(AIndex: Integer; const AText: string);
begin
  FMemo.Lines[AIndex] := AText;
end;

procedure TTyMemoOutputSurface.ScrollToEnd;
begin
  TTyMemoAccess(FMemo).SetTopLine(TTyMemoAccess(FMemo).MaxTopLine);
end;

function MakeOutputSurface(AMemo: TTyMemo): ITyOutputSurface;
begin
  Result := TTyMemoOutputSurface.Create(AMemo);
end;

function MakeOutputView(AMemo: TTyMemo): TTyOutputView;
begin
  Result := TTyOutputView.Create(MakeOutputSurface(AMemo));
end;

end.
