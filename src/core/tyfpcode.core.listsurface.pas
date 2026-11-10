unit tyfpcode.core.listsurface;

{$mode objfpc}{$H+}

interface

type
  TTyListRowId = Integer;

  ITyListSurface = interface
    ['{3E5A9C47-1D2B-4F86-A0C3-7B9E2D4F6A18}']
    procedure BeginUpdate;
    procedure Clear;
    function AddRow(const ATexts: array of string; const AIcon: string;
      AEnabled: Boolean): TTyListRowId;
    procedure EndUpdate;
    function SelectedRow: TTyListRowId;
    procedure SelectRow(ARow: TTyListRowId);
    procedure MoveSelection(ADelta: Integer);
  end;

const
  TyNoListRow = -1;

implementation

end.
