unit tyfpcode.ui.quickpickview;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.core.listsurface, tyfpcode.app.quickpick;

type
  TTyQuickPickView = class
  private
    FShown: TTyPickItems;
    FSurface: ITyListSurface;
    function InitialRow: TTyListRowId;
  public
    constructor Create(const ASurface: ITyListSurface);
    destructor Destroy; override;
    procedure Render(const AItems: TTyPickItems);
    function TrySelected(out AItem: TTyPickItem): Boolean;
    function TrySelectId(const AId: string): Boolean;
  end;

implementation

constructor TTyQuickPickView.Create(const ASurface: ITyListSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyQuickPickView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

function TTyQuickPickView.InitialRow: TTyListRowId;
var
  Index: Integer;
begin
  for Index := 0 to High(FShown) do
    if FShown[Index].Current then
      Exit(Index);
  for Index := 0 to High(FShown) do
    if FShown[Index].Enabled then
      Exit(Index);
  Result := TyNoListRow;
end;

procedure TTyQuickPickView.Render(const AItems: TTyPickItems);
var
  Index: Integer;
begin
  FShown := Copy(AItems, 0, Length(AItems));
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    for Index := 0 to High(FShown) do
      FSurface.AddRow([FShown[Index].Title, FShown[Index].Detail],
        FShown[Index].Icon, FShown[Index].Enabled);
    FSurface.SelectRow(InitialRow);
  finally
    FSurface.EndUpdate;
  end;
end;

function TTyQuickPickView.TrySelected(out AItem: TTyPickItem): Boolean;
var
  Row: TTyListRowId;
begin
  AItem := Default(TTyPickItem);
  Row := FSurface.SelectedRow;
  Result := (Row >= 0) and (Row < Length(FShown));
  if Result then
    AItem := FShown[Row];
end;

function TTyQuickPickView.TrySelectId(const AId: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FShown) do
    if FShown[Index].Id = AId then
    begin
      FSurface.SelectRow(Index);
      Exit(True);
    end;
  Result := False;
end;

end.
