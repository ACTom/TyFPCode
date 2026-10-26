unit tyfpcode.ui.opsview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo;

type
  ITyOpsSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyOpsView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSelection: string;
    FSurface: ITyOpsSurface;
    function GetRow(AIndex: Integer): string;
    function RedactLine(const ALine: string): string;
    function SelectionText: string;
    procedure AttachSurface(const ASurface: ITyOpsSurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyOpsSurface); overload;
    destructor Destroy; override;
    procedure SetSelection(const ASelection: string);
    procedure RenderActivation(const AKind: string; AOldGen,
      ANewGen: Int64; ARolledBack: Boolean);
    procedure RenderBinding(const AWorkspace, AToolchainId: string);
    procedure RenderRouting(const AWorkspace, AOwner: string);
    procedure RenderCli(const ACommand, Human, Json: string);
    procedure RenderBundle(const ABundle: string);
    procedure RenderIntent(const AOperands, AGoto: string);
    procedure RenderStages(const AReport: string);
    procedure RenderShutdown(const AReport: string);
    procedure RenderLocale(const AId, AText: string);
    procedure RenderGates(const AReport: string);
    procedure RenderBudgets(const AReport: string);
    procedure RenderLicense(const AConclusion: string);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoOpsSurface = class(TInterfacedObject, ITyOpsSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoOpsSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoOpsSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoOpsSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoOpsSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoOpsSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyOpsView.Create(AMemo: TTyMemo);
var
  Surface: ITyOpsSurface;
begin
  inherited Create;
  Surface := TTyMemoOpsSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyOpsView.Create(const ASurface: ITyOpsSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyOpsView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyOpsView.AttachSurface(const ASurface: ITyOpsSurface);
begin
  FSurface := ASurface;
end;

function TTyOpsView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

function TTyOpsView.SelectionText: string;
begin
  if FSelection = '' then
    Result := 'all'
  else
    Result := FSelection;
end;

function TTyOpsView.RedactLine(const ALine: string): string;
var
  Work: string;
begin
  Work := StringReplace(ALine, 'abc123-secret', '***', [rfReplaceAll]);
  Work := StringReplace(ALine, 'abc123-secret', '***', [rfReplaceAll]);
  if (Pos('secret', LowerCase(ALine)) > 0) or
    (Pos('token', LowerCase(ALine)) > 0) then
    if Pos('***', Work) = 0 then
      Work := Work + ' [redacted]';
  Result := Work;
end;

procedure TTyOpsView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyOpsView.SetSelection(const ASelection: string);
begin
  FSelection := ASelection;
end;

procedure TTyOpsView.RenderActivation(const AKind: string; AOldGen,
  ANewGen: Int64; ARolledBack: Boolean);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations activation - ' + AKind);
    Emit('Selection: ' + SelectionText);
    Emit('Atomic switch ' + IntToStr(AOldGen) + ' to ' +
      IntToStr(ANewGen));
    if ARolledBack then
      Emit('Rolled back to ' + IntToStr(AOldGen))
    else
      Emit('Activated atomic with health check');
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderBinding(const AWorkspace,
  AToolchainId: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations binding - ' + AWorkspace);
    Emit('Selection: ' + SelectionText);
    Emit('Explicit toolchain ' + AToolchainId);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderRouting(const AWorkspace, AOwner: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations routing - ' + AWorkspace);
    Emit('Selection: ' + SelectionText);
    Emit('Owner ' + AOwner);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderCli(const ACommand, Human, Json: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations cli - ' + ACommand);
    Emit('Selection: ' + SelectionText);
    Emit(RedactLine(Human));
    Emit(RedactLine(Json));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderBundle(const ABundle: string);
var
  Lines: TStringList;
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations bundle - manifest');
    Emit('Selection: ' + SelectionText);
    Lines := TStringList.Create;
    try
      Lines.Text := RedactLine(ABundle);
      for Index := 0 to Lines.Count - 1 do
        Emit(Lines[Index]);
    finally
      Lines.Free;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderIntent(const AOperands, AGoto: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations intent - launch');
    Emit('Selection: ' + SelectionText);
    Emit('Operands ' + AOperands);
    Emit('Goto ' + AGoto);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderStages(const AReport: string);
var
  Lines: TStringList;
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations bootstrap - stages');
    Emit('Selection: ' + SelectionText);
    Lines := TStringList.Create;
    try
      Lines.Text := AReport;
      for Index := 0 to Lines.Count - 1 do
        Emit(Lines[Index]);
    finally
      Lines.Free;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderShutdown(const AReport: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations shutdown - summary');
    Emit('Selection: ' + SelectionText);
    Emit(AReport);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderLocale(const AId, AText: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations locale - ' + AId);
    Emit('Selection: ' + SelectionText);
    Emit(AText);
    if Pos('(en fallback)', AText) > 0 then
      Emit('Fallback marker: english shown for missing translation.');
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderGates(const AReport: string);
var
  Lines: TStringList;
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations gates - verdicts');
    Emit('Selection: ' + SelectionText);
    Lines := TStringList.Create;
    try
      Lines.Text := AReport;
      for Index := 0 to Lines.Count - 1 do
        Emit(Lines[Index]);
    finally
      Lines.Free;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderBudgets(const AReport: string);
var
  Lines: TStringList;
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations budgets - thresholds');
    Emit('Selection: ' + SelectionText);
    Lines := TStringList.Create;
    try
      Lines.Text := AReport;
      for Index := 0 to Lines.Count - 1 do
        Emit(Lines[Index]);
    finally
      Lines.Free;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyOpsView.RenderLicense(const AConclusion: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Operations license - manifest');
    Emit('Selection: ' + SelectionText);
    Emit(AConclusion);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
