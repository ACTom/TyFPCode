unit tyfpcode.ui.extsdkview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo;

type
  ITyExtSdkSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyExtSdkView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSelection: string;
    FSurface: ITyExtSdkSurface;
    function GetRow(AIndex: Integer): string;
    function RedactLine(const ALine: string): string;
    function SelectionText: string;
    procedure AttachSurface(const ASurface: ITyExtSdkSurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyExtSdkSurface); overload;
    destructor Destroy; override;
    procedure SetSelection(const ASelection: string);
    procedure RenderScaffold(const AExtensionId: string;
      const APaths: array of string);
    procedure RenderBindings(const AUnitText: string);
    procedure RenderDevRoots(const ADevRoot, AExtensions, AState,
      ALogs, ATraces: string);
    procedure RenderTrace(const ADirection, ASession, ALine: string;
      AGeneration: Int64);
    procedure RenderContract(const AReport: string; APassed: Boolean);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoExtSdkSurface = class(TInterfacedObject, ITyExtSdkSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoExtSdkSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoExtSdkSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoExtSdkSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoExtSdkSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoExtSdkSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyExtSdkView.Create(AMemo: TTyMemo);
var
  Surface: ITyExtSdkSurface;
begin
  inherited Create;
  Surface := TTyMemoExtSdkSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyExtSdkView.Create(const ASurface: ITyExtSdkSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyExtSdkView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyExtSdkView.AttachSurface(const ASurface: ITyExtSdkSurface);
begin
  FSurface := ASurface;
end;

function TTyExtSdkView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

function TTyExtSdkView.SelectionText: string;
begin
  if FSelection = '' then
    Result := 'all'
  else
    Result := FSelection;
end;

function TTyExtSdkView.RedactLine(const ALine: string): string;
var
  EqualsAt, EndAt: Integer;
  Lower: string;
begin
  Lower := LowerCase(ALine);
  if (Pos('secret', Lower) = 0) and (Pos('token', Lower) = 0) and
    (Pos('password', Lower) = 0) and (Pos('bearer', Lower) = 0) then
    Exit(ALine);
  EqualsAt := Pos('=', ALine);
  if EqualsAt = 0 then
    Exit(ALine + ' [redacted]');
  EndAt := EqualsAt + 1;
  while (EndAt <= Length(ALine)) and
    not (ALine[EndAt] in [' ', #9, ';', ',']) do
    Inc(EndAt);
  Result := Copy(ALine, 1, EqualsAt) + '***' +
    Copy(ALine, EndAt, Length(ALine));
end;

procedure TTyExtSdkView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyExtSdkView.SetSelection(const ASelection: string);
begin
  FSelection := ASelection;
end;

procedure TTyExtSdkView.RenderScaffold(const AExtensionId: string;
  const APaths: array of string);
var
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('SDK scaffold - ' + AExtensionId);
    Emit('Selection: ' + SelectionText);
    for Index := 0 to High(APaths) do
      Emit('Plan: ' + APaths[Index]);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyExtSdkView.RenderBindings(const AUnitText: string);
var
  Lines: TStringList;
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('SDK bindings - preview');
    Emit('Selection: ' + SelectionText);
    Lines := TStringList.Create;
    try
      Lines.Text := AUnitText;
      for Index := 0 to Lines.Count - 1 do
        Emit(Lines[Index]);
    finally
      Lines.Free;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyExtSdkView.RenderDevRoots(const ADevRoot, AExtensions,
  AState, ALogs, ATraces: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('SDK dev profile - ' + ADevRoot);
    Emit('Selection: ' + SelectionText);
    Emit('Extensions: ' + AExtensions);
    Emit('State: ' + AState);
    Emit('Logs: ' + ALogs);
    Emit('Traces: ' + ATraces);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyExtSdkView.RenderTrace(const ADirection, ASession,
  ALine: string; AGeneration: Int64);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('SDK trace - ' + ASession);
    Emit('Selection: ' + SelectionText);
    Emit(ADirection + ' ' + ASession + ' g' +
      IntToStr(AGeneration) + ' ' + RedactLine(ALine));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyExtSdkView.RenderContract(const AReport: string;
  APassed: Boolean);
var
  Lines: TStringList;
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('SDK contract - verdict');
    Emit('Selection: ' + SelectionText);
    Lines := TStringList.Create;
    try
      Lines.Text := AReport;
      for Index := 0 to Lines.Count - 1 do
        Emit(Lines[Index]);
    finally
      Lines.Free;
    end;
    if APassed then
      Emit('verdict: pass with warnings only')
    else
      Emit('verdict: refused');
  finally
    FSurface.EndUpdate;
  end;
end;

end.
