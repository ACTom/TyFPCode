unit tyfpcode.ui.startcenterview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.core.startcentersurface;

function MakeStartCenterView(AMemo: TTyMemo): TTyStartCenterView;
function MakeStartCenterSurface(AMemo: TTyMemo): ITyStartCenterSurface;

implementation

type
  TTyMemoStartCenterSurface = class(TInterfacedObject, ITyStartCenterSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoStartCenterSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create('Start Center memo must be assigned');
  FMemo := AMemo;
end;

procedure TTyMemoStartCenterSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoStartCenterSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoStartCenterSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoStartCenterSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

function MakeStartCenterSurface(AMemo: TTyMemo): ITyStartCenterSurface;
begin
  Result := TTyMemoStartCenterSurface.Create(AMemo);
end;

function MakeStartCenterView(AMemo: TTyMemo): TTyStartCenterView;
begin
  Result := TTyStartCenterView.Create(MakeStartCenterSurface(AMemo));
end;

end.
