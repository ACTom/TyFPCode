unit tyfpcode.ui.renameview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.core.workspaceedit;

const
  RenameHeadingFormat = 'Rename preview - %s';
  RenameHeadingEmpty = 'Rename preview - no pending rename.';
  RenameNoOccurrence = 'No occurrences.';
  RenameFileFormat = '%s - base version %d';
  RenameSpanFormat = '  "%s" -> "%s" at offset %d';
  RenameRowIndent = '  ';

type
  ITyRenameSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyRenameView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyRenameSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyRenameSurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyRenameSurface); overload;
    destructor Destroy; override;
    procedure Render(const AEdit: TTyWorkspaceEdit;
      const ANewName: UnicodeString);
    procedure RenderEmpty;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoRenameSurface = class(TInterfacedObject, ITyRenameSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoRenameSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoRenameSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoRenameSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoRenameSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoRenameSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyRenameView.Create(AMemo: TTyMemo);
var
  Surface: ITyRenameSurface;
begin
  inherited Create;
  Surface := TTyMemoRenameSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyRenameView.Create(const ASurface: ITyRenameSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyRenameView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyRenameView.AttachSurface(const ASurface: ITyRenameSurface);
begin
  FSurface := ASurface;
end;

function TTyRenameView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyRenameView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 8);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyRenameView.Render(const AEdit: TTyWorkspaceEdit;
  const ANewName: UnicodeString);
var
  FileIndex, SpanIndex: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(Format(RenameHeadingFormat, [string(ANewName)]));
    if Length(AEdit.Files) = 0 then
      Emit(RenameNoOccurrence);
    for FileIndex := 0 to High(AEdit.Files) do
    begin
      Emit(Format(RenameFileFormat, [AEdit.Files[FileIndex].Path,
        AEdit.Files[FileIndex].BaseVersion]));
      for SpanIndex := 0 to High(AEdit.Files[FileIndex].Spans) do
        Emit(Format(RenameSpanFormat,
          [string(AEdit.Files[FileIndex].Spans[SpanIndex].ExpectedText),
           string(AEdit.Files[FileIndex].Spans[SpanIndex].Replacement),
           AEdit.Files[FileIndex].Spans[SpanIndex].Offset]));
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyRenameView.RenderEmpty;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(RenameHeadingEmpty);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
