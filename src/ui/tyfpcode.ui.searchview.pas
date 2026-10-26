unit tyfpcode.ui.searchview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.core.workspacesearch;

const
  SearchHeadingFormat = 'Workspace search - %s';
  SearchHeadingEmpty = 'Workspace search - no needle.';
  SearchNoMatch = 'No matches.';
  SearchRowFormat = '%s(%d,%d)';

type
  ITySearchSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTySearchView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITySearchSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITySearchSurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITySearchSurface); overload;
    destructor Destroy; override;
    procedure Render(const AReport: TTyWorkspaceSearchReport;
      const ANeedle: UnicodeString);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoSearchSurface = class(TInterfacedObject, ITySearchSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoSearchSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoSearchSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoSearchSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoSearchSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoSearchSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTySearchView.Create(AMemo: TTyMemo);
var
  Surface: ITySearchSurface;
begin
  inherited Create;
  Surface := TTyMemoSearchSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTySearchView.Create(const ASurface: ITySearchSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTySearchView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTySearchView.AttachSurface(const ASurface: ITySearchSurface);
begin
  FSurface := ASurface;
end;

function TTySearchView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTySearchView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 8);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTySearchView.Render(const AReport: TTyWorkspaceSearchReport;
  const ANeedle: UnicodeString);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if ANeedle = '' then
    begin
      Emit(SearchHeadingEmpty);
      Exit;
    end;
    Emit(Format(SearchHeadingFormat, [string(ANeedle)]));
    if Length(AReport.Results) = 0 then
      Emit(SearchNoMatch);
    for Index := 0 to High(AReport.Results) do
      Emit(Format(SearchRowFormat, [AReport.Results[Index].Path,
        AReport.Results[Index].Line, AReport.Results[Index].Column]));
  finally
    FSurface.EndUpdate;
  end;
end;

end.
