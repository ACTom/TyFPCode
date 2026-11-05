unit tyfpcode.ui.apiexplorerview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.doc.explorer;

const
  ApiExplorerViewEmpty = 'API Explorer - no symbol graph is loaded.';
  ApiExplorerViewHeadingFormat = 'API Explorer - %d nodes.';
  ApiExplorerViewMaxRows = 200;

type
  ITyApiExplorerSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyApiExplorerView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyApiExplorerSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyApiExplorerSurface);
    procedure Emit(const AText: string);
    procedure EmitNode(const ANode: TTyApiNode);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyApiExplorerSurface); overload;
    destructor Destroy; override;
    procedure RenderNodes(const ANodes: TTyApiNodes);
    procedure RenderEmpty;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoApiExplorerSurface = class(TInterfacedObject,
    ITyApiExplorerSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoApiExplorerSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create(
      'API explorer memo must be assigned');
  FMemo := AMemo;
end;

procedure TTyMemoApiExplorerSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoApiExplorerSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoApiExplorerSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoApiExplorerSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyApiExplorerView.Create(AMemo: TTyMemo);
var
  Surface: ITyApiExplorerSurface;
begin
  inherited Create;
  Surface := TTyMemoApiExplorerSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyApiExplorerView.Create(
  const ASurface: ITyApiExplorerSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyApiExplorerView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyApiExplorerView.AttachSurface(
  const ASurface: ITyApiExplorerSurface);
begin
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create(
      'API explorer surface must be assigned');
  FSurface := ASurface;
end;

function TTyApiExplorerView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyApiExplorerView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyApiExplorerView.EmitNode(const ANode: TTyApiNode);
var
  Row: string;
begin
  Row := ApiNodeKindName(ANode.Kind) + ' ' + ANode.QualifiedName;
  if ANode.Signature <> '' then
    Row := Row + ' : ' + ANode.Signature;
  if ANode.Visibility <> '' then
    Row := Row + ' [' + ANode.Visibility + ']';
  if ANode.HasDocumentation then
    Row := Row + ' (documented)';
  Emit(Row);
end;

procedure TTyApiExplorerView.RenderNodes(const ANodes: TTyApiNodes);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(ANodes) = 0 then
    begin
      Emit(ApiExplorerViewEmpty);
      Exit;
    end;
    Emit(Format(ApiExplorerViewHeadingFormat, [Length(ANodes)]));
    for Index := 0 to High(ANodes) do
    begin
      if FRowCount >= ApiExplorerViewMaxRows then
      begin
        Emit('truncated at ' + IntToStr(ApiExplorerViewMaxRows) +
          ' rows.');
        Break;
      end;
      EmitNode(ANodes[Index]);
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyApiExplorerView.RenderEmpty;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(ApiExplorerViewEmpty);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
