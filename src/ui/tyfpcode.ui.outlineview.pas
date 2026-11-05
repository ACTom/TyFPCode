unit tyfpcode.ui.outlineview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.lang.protocol;

resourcestring
  OutlineHeadingFormat = 'Outline - %d symbols';
  OutlineHeadingEmpty = 'Outline - nothing to show.';
  OutlineHeadingUnavailable = 'Outline - ';

const
  OutlineRowIndent = '  ';

type
  ITyOutlineSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyOutlineView = class
  private
    FLines: array of Integer;
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyOutlineSurface;
    function GetLine(AIndex: Integer): Integer;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyOutlineSurface);
    procedure Emit(const AText: string; ALine: Integer);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyOutlineSurface); overload;
    destructor Destroy; override;
    function LineForRow(ARow: Integer): Integer;
    procedure Render(const AItems: TTyLangItems);
    procedure RenderUnavailable(const AReason: string);
    property Lines[AIndex: Integer]: Integer read GetLine;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoOutlineSurface = class(TInterfacedObject, ITyOutlineSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoOutlineSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoOutlineSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoOutlineSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoOutlineSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoOutlineSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyOutlineView.Create(AMemo: TTyMemo);
var
  Surface: ITyOutlineSurface;
begin
  inherited Create;
  Surface := TTyMemoOutlineSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyOutlineView.Create(const ASurface: ITyOutlineSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyOutlineView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyOutlineView.AttachSurface(const ASurface: ITyOutlineSurface);
begin
  FSurface := ASurface;
end;

function TTyOutlineView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

function TTyOutlineView.GetLine(AIndex: Integer): Integer;
begin
  Result := FLines[AIndex];
end;

function TTyOutlineView.LineForRow(ARow: Integer): Integer;
begin
  Result := 0;
  if (ARow < 0) or (ARow >= FRowCount) then
    Exit;
  Result := FLines[ARow];
end;

procedure TTyOutlineView.Emit(const AText: string; ALine: Integer);
begin
  if FRowCount = Length(FRows) then
  begin
    SetLength(FRows, FRowCount + 16);
    SetLength(FLines, FRowCount + 16);
  end;
  FRows[FRowCount] := AText;
  FLines[FRowCount] := ALine;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyOutlineView.Render(const AItems: TTyLangItems);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(AItems) = 0 then
    begin
      Emit(OutlineHeadingEmpty, 0);
      Exit;
    end;
    Emit(Format(OutlineHeadingFormat, [Length(AItems)]), 0);
    for Index := 0 to High(AItems) do
      Emit(OutlineRowIndent + AItems[Index].Text, AItems[Index].Line);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOutlineView.RenderUnavailable(const AReason: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(OutlineHeadingUnavailable + AReason, 0);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
