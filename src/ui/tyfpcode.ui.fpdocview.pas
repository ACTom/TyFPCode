unit tyfpcode.ui.fpdocview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.doc.fpdoc;

const
  FpdocViewEmpty = 'FPDoc - no FPDoc document is open.';
  FpdocViewNoCoverage = 'FPDoc - no coverage for that unit.';
  FpdocViewNoPreview = 'FPDoc - no preview for that node.';

type
  ITyFpdocSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyFpdocView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyFpdocSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyFpdocSurface);
    procedure Emit(const AText: string);
    procedure EmitDiagnostic(const ADiagnostic: TTyFpdocDiagnostic);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyFpdocSurface); overload;
    destructor Destroy; override;
    procedure RenderCoverage(const ACoverage: TTyFpdocCoverage);
    procedure RenderPreview(const AQualifiedName, APreview: string);
    procedure RenderDiagnostics(const ADiagnostics: TTyFpdocDiagnostics);
    procedure RenderEmpty;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

function FpdocDiagnosticKindName(AKind: TTyFpdocDiagnosticKind): string;

implementation

function FpdocDiagnosticKindName(AKind: TTyFpdocDiagnosticKind): string;
begin
  case AKind of
    fdkMissingDocumentation: Result := 'missing-documentation';
    fdkOrphanedElement: Result := 'orphaned-element';
    fdkDuplicateMapping: Result := 'duplicate-mapping';
    fdkBrokenReference: Result := 'broken-reference';
    fdkBuildError: Result := 'build-error';
  end;
end;

type
  TTyMemoFpdocSurface = class(TInterfacedObject, ITyFpdocSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoFpdocSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create('FPDoc memo must be assigned');
  FMemo := AMemo;
end;

procedure TTyMemoFpdocSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoFpdocSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoFpdocSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoFpdocSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyFpdocView.Create(AMemo: TTyMemo);
var
  Surface: ITyFpdocSurface;
begin
  inherited Create;
  Surface := TTyMemoFpdocSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyFpdocView.Create(const ASurface: ITyFpdocSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyFpdocView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyFpdocView.AttachSurface(const ASurface: ITyFpdocSurface);
begin
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create('FPDoc surface must be assigned');
  FSurface := ASurface;
end;

function TTyFpdocView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyFpdocView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyFpdocView.EmitDiagnostic(
  const ADiagnostic: TTyFpdocDiagnostic);
begin
  Emit(FpdocDiagnosticKindName(ADiagnostic.Kind) + ' ' +
    ADiagnostic.NodeName + ': ' + ADiagnostic.MessageText);
end;

procedure TTyFpdocView.RenderCoverage(const ACoverage: TTyFpdocCoverage);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if ACoverage.UnitName = '' then
    begin
      Emit(FpdocViewNoCoverage);
      Exit;
    end;
    Emit('FPDoc coverage - ' + ACoverage.UnitName + ': ' +
      IntToStr(ACoverage.DocumentedSymbols) + ' of ' +
      IntToStr(ACoverage.TotalSymbols) + ' documented.');
    for Index := 0 to High(ACoverage.UndocumentedNames) do
      Emit('undocumented: ' + ACoverage.UndocumentedNames[Index]);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyFpdocView.RenderPreview(const AQualifiedName,
  APreview: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if APreview = '' then
    begin
      Emit(FpdocViewNoPreview);
      Exit;
    end;
    Emit('FPDoc preview - ' + AQualifiedName + ':');
    Emit(APreview);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyFpdocView.RenderDiagnostics(
  const ADiagnostics: TTyFpdocDiagnostics);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(ADiagnostics) = 0 then
    begin
      Emit('FPDoc - no diagnostics.');
      Exit;
    end;
    Emit('FPDoc - ' + IntToStr(Length(ADiagnostics)) +
      ' diagnostics:');
    for Index := 0 to High(ADiagnostics) do
      EmitDiagnostic(ADiagnostics[Index]);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyFpdocView.RenderEmpty;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(FpdocViewEmpty);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
